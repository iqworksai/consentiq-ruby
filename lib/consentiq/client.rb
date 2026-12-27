# frozen_string_literal: true

require 'json'
require 'securerandom'
require 'uri'

module ConsentIQ
  # The ConsentIQ server API client.
  #
  # @example
  #   consentiq = ConsentIQ::Client.new(
  #     base_url: 'https://consent.iqworks.ai',
  #     api_key: ENV.fetch('CONSENTIQ_KEY'),
  #     identity_secret: ENV['CONSENTIQ_IDENTITY_SECRET']
  #   )
  class Client
    include SecretHolder

    # @return [ConsentPoints]
    attr_reader :consent_points
    # @return [Consents]
    attr_reader :consents

    # @param base_url [String] the ConsentIQ host your properties live on, as the integration guide shows it
    # @param api_key [String, nil] a server API key (iqk_...) from the property's Credentials; needed to record consent
    # @param identity_secret [String, nil] the property's identity secret; needed for consents.status
    #   unless you pass identity_token
    # @param timeout [Numeric] seconds each attempt may take to connect, send and read
    # @param retries [Integer] retries after the first attempt
    # @param base_delay [Numeric] first backoff in seconds, doubled each retry
    # @param max_delay [Numeric] ceiling in seconds on any one wait, including a server's Retry-After
    # @param transport [#call, nil] replaces the Net::HTTP transport; see {NetHTTPTransport}
    # @raise [ArgumentError] when base_url is not http(s), the API key holds a line break, or retries is negative
    def initialize(base_url:, api_key: nil, identity_secret: nil, timeout: 10, retries: 3, base_delay: 0.5,
                   max_delay: 30, transport: nil)
      unless base_url.is_a?(String) && base_url.match?(%r{\Ahttps?://})
        raise ArgumentError,
              'base_url is required: the ConsentIQ host from the integration guide, starting with https://'
      end

      # A line break in a header value would let it write headers of its own.
      raise ArgumentError, 'api_key must not contain a line break' if api_key.is_a?(String) && api_key.match?(/[\r\n]/)

      @base_url = base_url
      @http_options = { timeout: timeout, retries: retries, base_delay: base_delay, max_delay: max_delay,
                        transport: transport || NetHTTPTransport.new }
      api = Api.new(HTTPClient.new(**@http_options), base_url)
      @consent_points = ConsentPoints.new(api)
      @consents = Consents.new(api, api_key, identity_secret)
    end

    # An inbound webhook endpoint, sharing this client's transport and its retry and timeout settings.
    #
    # @param url [String] the endpoint URL from Settings > Inbound webhooks
    # @param secret [String] the endpoint's signing secret
    # @return [InboundWebhook]
    def inbound_webhook(url:, secret:)
      InboundWebhook.new(url: url, secret: secret, **@http_options)
    end

    # @api private
    class Api
      def initialize(http, base_url)
        @http = http
        @base_url = without_trailing_slashes(base_url)
      end

      def call(operation, model:, path_params: {}, query: {}, body: nil, headers: nil, idempotency_key: nil)
        @http.send_request(method: operation.method, url: url_for(operation, path_params, query), model: model,
                           body: body.nil? ? nil : JSON.generate(body), headers: headers,
                           idempotency_key: idempotency_key)
      end

      def inspect
        "#<#{self.class.name}>"
      end

      private

      # A loop rather than %r{/+\z}, which backtracks quadratically on a long run of slashes not at the end.
      def without_trailing_slashes(url)
        finish = url.length
        finish -= 1 while finish.positive? && url[finish - 1] == '/'
        url[0, finish]
      end

      def url_for(operation, path_params, query)
        path = operation.build_path(path_params)
        search = URI.encode_www_form(query.reject { |_, v| v.nil? || v == '' })
        "#{@base_url}#{path}#{"?#{search}" unless search.empty?}"
      end
    end

    # Reads consent pages.
    class ConsentPoints
      # @api private
      def initialize(api)
        @api = api
      end

      # Reads a consent page: its consent items, notice and settings.
      #
      # @param token [String] the consent point token
      # @param lang [String, nil] the language to read it in
      # @return [Generated::ConsentPoint]
      # @raise [Error] when ConsentIQ refuses the read or does not answer, or answers with a consent page
      #   that lacks a required field (+INVALID_RESPONSE+)
      def get(token, lang: nil)
        _, _, point = @api.call(Generated::Operations::GET_CONSENT_POINT, model: Generated::ConsentPoint,
                                                                          path_params: { 'token' => token },
                                                                          query: { lang: lang })
        point
      end
    end

    # Records and checks consent.
    class Consents
      include SecretHolder

      # @api private
      def initialize(api, api_key, identity_secret)
        @api = api
        @api_key = api_key
        @identity_secret = identity_secret
      end

      # Records a consent decision. Send +email+ or +phone+, and +items+ or +refusal: true+.
      #
      # Each save carries an idempotency key, and a failed or timed-out request is retried with the
      # same key, so a retry returns the first record instead of creating a second one.
      #
      # @param token [String] the consent point token
      # @param email [String, nil]
      # @param phone [String, nil] in E.164 form, or national with +phone_country+
      # @param items [Hash{String => Boolean}, nil] consent item ID to granted or declined; every
      #   required item must be true
      # @param refusal [Boolean] records an all-declined decision in place of +items+
      # @param phone_country [String, nil] two-letter country code for a phone number sent without its country code
      # @param channel [String, nil] where the person agreed: one of {SERVER_CHANNELS}
      # @param evidence_ref [String, nil] a call ID, recording reference or conversation ID that proves the
      #   person agreed
      # @param lang [String, nil] language code the notice was shown in
      # @param identity_token [String, nil] a v2 identity token, which records the consent as verified
      #   by your organization
      # @param idempotency_key [String, nil] makes the save safe to repeat: the same key with the same
      #   request returns the first record for a day. One is generated when omitted; pass your own to
      #   keep that safety across restarts.
      # @return [RecordConsentResult]
      # @raise [ArgumentError] on missing or conflicting input, before anything is sent
      # @raise [Error] when ConsentIQ refuses the save or does not answer
      def record(token:, email: nil, phone: nil, items: nil, refusal: false, phone_country: nil, channel: nil,
                 evidence_ref: nil, lang: nil, identity_token: nil, idempotency_key: nil)
        check_record_input(email, phone, items, refusal)
        key = idempotency_key || SecureRandom.uuid
        unless ConsentIQ.valid_idempotency_key?(key)
          raise ArgumentError, 'idempotency_key must be 8 to 128 letters, digits, hyphens or underscores'
        end

        request = collect_request(token: token, email: email, phone: phone, items: items, refusal: refusal,
                                  phone_country: phone_country, channel: channel, evidence_ref: evidence_ref,
                                  lang: lang, identity_token: identity_token)
        response, _, answer = save(request, key)
        RecordConsentResult.new(
          consent_id: answer.consent_id, proof_hash: answer.proof_hash, consent: answer.consent,
          replayed: response.headers[IDEMPOTENCY_REPLAYED_HEADER.downcase] == 'true'
        )
      end

      # Checks whether a person already consented on a consent page.
      #
      # @param token [String] the consent point token
      # @param identifier [String] the person's email or phone number (E.164)
      # @param identity_token [String, nil] sent as is; without it the client signs one with its identity_secret
      # @param redirect [String, nil] a URL on one of the consent page's redirect origins, returned
      #   signed as redirect_url when the person may skip
      # @return [ConsentStatusResult]
      # @raise [ArgumentError] when there is neither an identity_secret nor an identity_token
      # @raise [Error] when ConsentIQ refuses the check or does not answer
      def status(token:, identifier:, identity_token: nil, redirect: nil)
        identity_token = presence(identity_token) || sign_for(identifier, token)
        request = Generated::ConsentStatusRequest.new(token: token, identifier: identifier,
                                                      identity_token: identity_token, redirect: presence(redirect))
        _, _, answer = @api.call(Generated::Operations::GET_CONSENT_STATUS, body: request.to_h,
                                                                            model: Generated::ConsentStatusResponse)
        ConsentStatusResult.new(skip: answer.skip == true, consent_id: presence(answer.consent_id),
                                redirect_url: presence(answer.redirect_url))
      end

      private

      def check_record_input(email, phone, items, refusal)
        if presence(@api_key).nil?
          raise ArgumentError,
                "api_key is required to record consent: create a server API key under the property's Credentials"
        end
        raise ArgumentError, 'Send exactly one of email or phone' unless [email, phone].compact.length == 1
        return if (refusal ? true : false) == items.nil?

        raise ArgumentError, 'Send exactly one of items or refusal: true'
      end

      def collect_request(token:, email:, phone:, items:, refusal:, **optional)
        Generated::CollectRequest.new(
          token: token, mode: Generated::Protocol::COLLECT_SERVER_MODE, email: email, phone: phone,
          refusal: refusal ? true : nil, consent_item_consents: refusal ? nil : items,
          **optional.transform_values { |value| presence(value) }
        )
      end

      def save(request, key)
        api_key = @api_key
        @api.call(Generated::Operations::RECORD_CONSENT, body: request.to_h, idempotency_key: key,
                                                         model: Generated::CollectResponse,
                                                         headers: -> { { 'authorization' => "Bearer #{api_key}" } })
      end

      def sign_for(identifier, token)
        if presence(@identity_secret).nil?
          raise ArgumentError, 'identity_secret is required to check consent from a server, or pass identity_token'
        end

        Identity.sign(identifier: identifier, consent_point_token: token, secret: @identity_secret)
      end

      def presence(value)
        value.nil? || value == '' ? nil : value
      end
    end

    private

    def inspect_details
      "base_url=#{@base_url.inspect}"
    end
  end
end
