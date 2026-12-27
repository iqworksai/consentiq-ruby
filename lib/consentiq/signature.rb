# frozen_string_literal: true

require 'json'
require 'openssl'

module ConsentIQ
  # @api private
  module Signature
    FAILURE = Generated::WebhookVerificationFailure
    TIMESTAMP = /\A[0-9]{1,12}\z/
    CANDIDATE = /\A[0-9a-fA-F]{64}\z/
    RACK_HEADER = "HTTP_#{SIGNATURE_HEADER.upcase.tr('-', '_')}".freeze

    module_function

    # OpenSSL signs with an empty key without complaint, and anyone can make that signature.
    def require_secret(secret)
      return if secret.is_a?(String) && !secret.empty?

      raise ArgumentError, 'secret is required: it is empty or missing, so check the environment variable it comes from'
    end

    def hmac_hex(secret, timestamp, body)
      OpenSSL::HMAC.hexdigest('SHA256', secret, "#{timestamp}.".b + body.b)
    end

    def sign(raw_body, secret, timestamp: nil)
      require_secret(secret)
      timestamp ||= Time.now.to_i
      "t=#{timestamp},v1=#{hmac_hex(secret, timestamp, String(raw_body))}"
    end

    # A header sent more than once reads as its values joined with ", ", as fetch's Headers joins them.
    def read_header(headers, name)
      return nil if headers.nil?

      values = if headers.is_a?(Hash)
                 wanted = name.downcase
                 headers.select { |k, _| k.to_s.downcase == wanted || k.to_s == RACK_HEADER }.values
               else
                 [headers[name]]
               end
      values = values.flatten.compact.map(&:to_s)
      values.empty? ? nil : values.join(', ')
    end

    # Read as the server reads it: split on commas, trim each part, and let the first = split key from
    # value. The last t counts; every v1 of exactly 64 hex characters is a candidate.
    def parse(header)
      timestamp = nil
      candidates = []
      text(header).split(',').each do |piece|
        eq = piece.index('=')
        next if eq.nil? || eq.zero?

        key = piece[0...eq].gsub(Identity::EDGE_SPACE, '')
        value = piece[(eq + 1)..].gsub(Identity::EDGE_SPACE, '')
        timestamp = value if key == 't'
        candidates << value.downcase if key == 'v1' && CANDIDATE.match?(value)
      end
      return nil unless timestamp && TIMESTAMP.match?(timestamp) && !candidates.empty?

      [timestamp, candidates]
    end

    # Trimmed as identifiers are, with JavaScript's trim; bytes that are not UTF-8 read as Latin-1.
    def text(header)
      utf8 = header.b.force_encoding(Encoding::UTF_8)
      utf8.valid_encoding? ? utf8 : header.b.force_encoding(Encoding::ISO_8859_1).encode(Encoding::UTF_8)
    end

    def verify(raw_body, headers, secret, tolerance_seconds: SIGNATURE_TOLERANCE_SECONDS, now: nil)
      require_secret(secret)
      unless tolerance_seconds.is_a?(Integer) && !tolerance_seconds.negative?
        raise ArgumentError, 'tolerance_seconds must be a whole number of seconds, 0 or more'
      end

      timestamp, candidates = read_signature(headers)
      if ((now || Time.now.to_i) - Integer(timestamp, 10)).abs > tolerance_seconds
        raise WebhookVerificationError.new(FAILURE::TIMESTAMP_OUT_OF_TOLERANCE,
                                           'The signature timestamp is too far from now')
      end

      body = String(raw_body)
      check_mac(hmac_hex(secret, timestamp, body), candidates)
      parse_event(body)
    end

    def read_signature(headers)
      header = read_header(headers, SIGNATURE_HEADER).to_s
      if header.empty?
        raise WebhookVerificationError.new(FAILURE::MISSING_SIGNATURE, "The #{SIGNATURE_HEADER} header is missing")
      end

      parse(header) || raise(WebhookVerificationError.new(FAILURE::MALFORMED_SIGNATURE,
                                                          "The #{SIGNATURE_HEADER} header is not t=<seconds>,v1=<hex>"))
    end

    # Every candidate is compared, so the time taken does not say which one matched.
    def check_mac(expected, candidates)
      matched = candidates.map { |given| OpenSSL.fixed_length_secure_compare(given, expected) }
      return if matched.any?

      raise WebhookVerificationError.new(FAILURE::SIGNATURE_MISMATCH,
                                         'The signature does not match this body and secret')
    end

    def parse_event(body)
      event = begin
        JSON.parse(body.dup.force_encoding(Encoding::UTF_8))
      rescue JSON::ParserError, EncodingError
        raise WebhookVerificationError.new(FAILURE::INVALID_PAYLOAD, 'The body is not JSON')
      end
      unless event.is_a?(Hash) && event['type'].is_a?(String)
        raise WebhookVerificationError.new(FAILURE::INVALID_PAYLOAD, 'The body is not a ConsentIQ event')
      end

      VerifiedWebhook.new(event)
    end
  end
end
