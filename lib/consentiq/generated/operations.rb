# Code generated from the ConsentIQ OpenAPI spec. DO NOT EDIT.
# frozen_string_literal: true

require 'erb'

module ConsentIQ
  module Generated
    # One endpoint of the ConsentIQ server API. path has \{name} placeholders; idempotent is true when it
    # takes an Idempotency-Key header; auth is 'bearer', 'signature' or nil.
    Operation = Struct.new(
      :operation_id,
      :method,
      :path,
      :path_params,
      :query_params,
      :idempotent,
      :auth,
      :request_body,
      :response,
      :success_statuses,
      :error_codes,
      keyword_init: true,
    ) do
      # The path with each parameter percent-encoded as one path segment. Raises ArgumentError when one is missing, empty, blank, "." or "..".
      def build_path(params)
        path_params.reduce(path) do |result, name|
          value = params[name] || params[name.to_sym]
          raise ArgumentError, "#{operation_id} needs the path parameter #{name}" if value.nil? || value.to_s.strip.empty? || %w[. ..].include?(value.to_s)

          result.gsub("{#{name}}") { ERB::Util.url_encode(value.to_s) }
        end
      end
    end

    module Operations
      # Read a consent page
      GET_CONSENT_POINT = Operation.new(
        operation_id: 'getConsentPoint',
        method: 'GET',
        path: '/api/public/consent-point/{token}',
        path_params: ['token'].freeze,
        query_params: ['lang', 'ui'].freeze,
        idempotent: false,
        auth: nil,
        request_body: nil,
        response: 'ConsentPoint',
        success_statuses: [200].freeze,
        error_codes: ['NOT_FOUND', 'RATE_LIMITED', 'SERVICE_UNAVAILABLE'].freeze,
      ).freeze

      # Check whether a person already consented
      GET_CONSENT_STATUS = Operation.new(
        operation_id: 'getConsentStatus',
        method: 'POST',
        path: '/api/public/consent-status',
        path_params: [].freeze,
        query_params: [].freeze,
        idempotent: false,
        auth: nil,
        request_body: 'ConsentStatusRequest',
        response: 'ConsentStatusResponse',
        success_statuses: [200].freeze,
        error_codes: ['CAPTCHA_REQUIRED', 'INTERNAL_ERROR', 'MISSING_REQUIRED_FIELD', 'NOT_FOUND', 'ORIGIN_NOT_ALLOWED', 'RATE_LIMITED', 'SERVICE_UNAVAILABLE'].freeze,
      ).freeze

      # Record a consent decision
      RECORD_CONSENT = Operation.new(
        operation_id: 'recordConsent',
        method: 'POST',
        path: '/api/public/collect',
        path_params: [].freeze,
        query_params: [].freeze,
        idempotent: true,
        auth: 'bearer',
        request_body: 'CollectRequest',
        response: 'CollectResponse',
        success_statuses: [200].freeze,
        error_codes: ['CAPTCHA_FAILED', 'CAPTCHA_REQUIRED', 'CONFLICT', 'FORBIDDEN', 'IDENTITY_NOT_VERIFIED', 'INTERNAL_ERROR', 'INVALID_INPUT', 'MISSING_REQUIRED_FIELD', 'NOT_FOUND', 'ORIGIN_NOT_ALLOWED', 'RATE_LIMITED', 'SERVICE_UNAVAILABLE', 'UNAUTHORIZED', 'VALIDATION_ERROR'].freeze,
      ).freeze

      # Send an event from your own systems
      SEND_INBOUND_EVENT = Operation.new(
        operation_id: 'sendInboundEvent',
        method: 'POST',
        path: '/api/public/webhooks/in/{endpointId}',
        path_params: ['endpointId'].freeze,
        query_params: [].freeze,
        idempotent: false,
        auth: 'signature',
        request_body: 'InboundEvent',
        response: 'InboundResponse',
        success_statuses: [200, 202].freeze,
        error_codes: ['CONFLICT', 'INTERNAL_ERROR', 'INVALID_INPUT', 'MISSING_REQUIRED_FIELD', 'NOT_FOUND', 'PAYLOAD_TOO_LARGE', 'RATE_LIMITED', 'SERVICE_UNAVAILABLE', 'UNAUTHORIZED', 'VALIDATION_ERROR'].freeze,
      ).freeze

      ALL = {
        'getConsentPoint' => GET_CONSENT_POINT,
        'getConsentStatus' => GET_CONSENT_STATUS,
        'recordConsent' => RECORD_CONSENT,
        'sendInboundEvent' => SEND_INBOUND_EVENT,
      }.freeze
    end
  end
end
