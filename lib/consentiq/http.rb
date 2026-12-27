# frozen_string_literal: true

require 'json'
require 'net/http'
require 'openssl'
require 'time'
require 'timeout'
require 'uri'
require 'zlib'

module ConsentIQ
  # What a transport hands back: +status+ is an Integer, +headers+ a Hash with lower-case names and
  # +body+ the raw String.
  Response = Struct.new(:status, :headers, :body, keyword_init: true)

  # Raised by a transport when an answer is larger than it will read. +status+ and +headers+ are the
  # answer's, when the transport knows them: an oversized 2xx is INVALID_RESPONSE, while any other
  # status is handled as that status with no body.
  class ResponseTooLargeError < StandardError
    attr_reader :status, :headers

    def initialize(message = nil, status: nil, headers: {})
      super(message)
      @status = status
      @headers = headers
    end
  end

  # The default transport, on Net::HTTP. It never follows a redirect and reads at most
  # {MAX_BODY_BYTES} of an answer.
  #
  # Anything that responds to +call(method:, url:, headers:, body:, timeout:)+ and returns a
  # {Response} can stand in for it. It must not follow redirects: the client refuses a 3xx so the API
  # key never reaches another host. Raise one of {NETWORK_ERRORS} when the request may not have
  # arrived or its answer was lost; any other exception passes through to the caller untouched.
  class NetHTTPTransport
    MAX_BODY_BYTES = 10 * 1024 * 1024

    def call(method:, url:, headers:, body:, timeout:)
      uri = URI.parse(url)
      connection(uri, timeout).start do |http|
        request = Net::HTTPGenericRequest.new(method, !body.nil?, true, uri.request_uri, headers)
        request.body = body unless body.nil?
        http.request(request) { |response| return to_response(response) }
      end
    end

    private

    def connection(uri, timeout)
      http = Net::HTTP.new(uri.hostname, uri.port)
      http.use_ssl = uri.scheme == 'https'
      http.open_timeout = timeout
      http.read_timeout = timeout
      http.write_timeout = timeout
      # The client retries with backoff and keeps the idempotency key; Net::HTTP's own silent retry would not.
      http.max_retries = 0
      http
    end

    def to_response(response)
      headers = {}
      response.each_header { |name, value| headers[name.downcase] = value }
      status = response.code.to_i
      Response.new(status: status, headers: headers, body: read_capped(response, status, headers))
    end

    def read_capped(response, status, headers)
      body = +''
      response.read_body do |chunk|
        body << chunk
        next if body.bytesize <= MAX_BODY_BYTES

        raise ResponseTooLargeError.new("ConsentIQ's answer is over #{MAX_BODY_BYTES} bytes",
                                        status: status, headers: headers)
      end
      body
    end
  end

  # The exceptions a transport raises when a request may not have arrived or its answer was lost.
  # They are retried; anything else is a bug or a refusal and is raised as it is.
  NETWORK_ERRORS = [Timeout::Error, SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError,
                    Net::HTTPBadResponse, Net::ProtocolError, Zlib::Error].freeze

  # @api private
  #
  # Every request this SDK sends is safe to repeat: reads, a consent save carrying an Idempotency-Key,
  # and an inbound event carrying its event_id. So network failures, timeouts and transient statuses
  # are all retried with the same request.
  class HTTPClient
    RETRY_STATUSES = [429, 500, 502, 503, 504].freeze
    USER_AGENT = "consentiq-ruby/#{VERSION}".freeze

    Request = Struct.new(:http_method, :url, :body, :headers, :idempotency_key, :model, keyword_init: true)
    Outcome = Struct.new(:result, :error, :cause, :retryable, :retry_after, :may_have_succeeded, keyword_init: true)

    def initialize(timeout: 10, retries: 3, base_delay: 0.5, max_delay: 30, transport: nil)
      unless retries.is_a?(Integer) && !retries.negative?
        raise ArgumentError, 'retries must be a whole number, 0 or more; 0 sends each request once'
      end

      @timeout = timeout
      @retries = retries
      @base_delay = base_delay
      @max_delay = max_delay
      @transport = transport || NetHTTPTransport.new
    end

    # headers is a callable, rebuilt for every attempt so a signed request carries a fresh timestamp.
    # model is the generated class a 2xx answer must fit; it comes back read as the third element.
    def send_request(method:, url:, model:, body: nil, headers: nil, idempotency_key: nil)
      run(Request.new(http_method: method, url: url, body: body, headers: headers, idempotency_key: idempotency_key,
                      model: model))
    end

    def inspect
      "#<#{self.class.name} timeout=#{@timeout} retries=#{@retries}>"
    end

    private

    def run(request)
      outcome = nil
      (0..@retries).each do |attempt|
        sleep(backoff(attempt - 1, outcome.retry_after)) if attempt.positive?
        # Kept across attempts: a refusal that follows a lost answer does not undo what that attempt did.
        outcome = attempt_once(request, outcome&.may_have_succeeded || false)
        return outcome.result if outcome.result
        break unless outcome.retryable
      end
      raise outcome.error, cause: outcome.cause
    end

    def attempt_once(request, earlier)
      response = @transport.call(method: request.http_method, url: request.url, body: request.body,
                                 timeout: @timeout, headers: request_headers(request))
    rescue ResponseTooLargeError => e
      too_large(e, earlier, request.idempotency_key)
    rescue *NETWORK_ERRORS => e
      lost(e, request.idempotency_key)
    else
      parsed = read_object(response.body)
      return answered(response, parsed, request) if (200..299).cover?(response.status)

      refused(response, parsed, earlier, request.idempotency_key)
    end

    def too_large(error, earlier, key)
      if error.status.nil? || (200..299).cover?(error.status)
        return invalid(error.message, error.status || 0, key, cause: error)
      end

      refused(Response.new(status: error.status, headers: error.headers, body: nil), nil, earlier, key)
    end

    def lost(cause, key)
      timed_out = cause.is_a?(Timeout::Error)
      error = Error.new(timed_out ? 'ConsentIQ did not answer in time' : 'Could not reach ConsentIQ',
                        status: 0, error_code: timed_out ? 'TIMEOUT' : 'NETWORK_ERROR',
                        may_have_succeeded: true, idempotency_key: key)
      Outcome.new(error: error, cause: cause, retryable: true, may_have_succeeded: true)
    end

    # The server acted on a 2xx, so an answer it cannot be read from is not retried.
    def answered(response, parsed, request)
      if parsed.nil?
        return invalid('ConsentIQ answered with something other than a JSON object', response.status,
                       request.idempotency_key)
      end

      Outcome.new(result: [response, parsed, ResponseModel.read(request.model, parsed)])
    rescue ResponseModel::Mismatch => e
      invalid(e.message, response.status, request.idempotency_key)
    end

    def invalid(message, status, key, cause: nil)
      error = Error.new(message, status: status, error_code: 'INVALID_RESPONSE', may_have_succeeded: true,
                                 idempotency_key: key)
      Outcome.new(error: error, cause: cause, retryable: false, may_have_succeeded: true)
    end

    # A 3xx lands here too: redirects are never followed, so credentials never reach another host.
    def refused(response, parsed, earlier, key)
      in_progress = response.status == 409 &&
                    parsed&.fetch('code', nil) == Generated::ConflictCode::IDEMPOTENCY_IN_PROGRESS
      may_have_succeeded = earlier || response.status >= 500 || in_progress
      error = Error.from_response(response.status, parsed, may_have_succeeded: may_have_succeeded,
                                                           idempotency_key: key)
      Outcome.new(error: error, may_have_succeeded: may_have_succeeded,
                  retryable: in_progress || RETRY_STATUSES.include?(response.status),
                  retry_after: retry_after_seconds(response.headers))
    end

    def request_headers(request)
      headers = { 'accept' => 'application/json', 'user-agent' => USER_AGENT }
      headers['content-type'] = 'application/json' unless request.body.nil?
      headers[IDEMPOTENCY_HEADER.downcase] = request.idempotency_key unless request.idempotency_key.nil?
      headers.merge!(request.headers.call) if request.headers
      headers
    end

    def backoff(attempt, retry_after)
      exponential = @base_delay * (2**attempt)
      jittered = (exponential / 2.0) + (rand * (exponential / 2.0))
      [retry_after || jittered, @max_delay].min
    end

    # Whole delta-seconds or an HTTP-date, as RFC 9110 allows; anything else is ignored.
    def retry_after_seconds(headers)
      value = headers ? headers['retry-after'].to_s.strip : ''
      return nil if value.empty?
      return Integer(value, 10) if value.match?(/\A[0-9]+\z/)

      [Time.httpdate(value) - Time.now, 0].max
    rescue ArgumentError
      nil
    end

    # Every ConsentIQ answer is a JSON object; anything else, such as a proxy's page, reads as nil.
    def read_object(text)
      value = JSON.parse(text.to_s)
      value.is_a?(Hash) ? value : nil
    rescue JSON::ParserError, EncodingError
      nil
    end
  end
end
