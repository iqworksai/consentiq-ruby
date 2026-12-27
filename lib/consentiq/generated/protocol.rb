# Code generated from the ConsentIQ OpenAPI spec. DO NOT EDIT.
# frozen_string_literal: true

module ConsentIQ
  module Generated
    # The protocol rules the spec publishes under x-consentiq-protocol.
    module Protocol
      API_VERSION = '1.0.0'
      COLLECT_SERVER_MODE = 'api'
      ERROR_REASONS = ['captcha_required'].freeze
      IDEMPOTENCY_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_'
      IDEMPOTENCY_CONFLICT_CODES = ['idempotency_in_progress', 'idempotency_key_reused'].freeze
      IDEMPOTENCY_HEADER = 'Idempotency-Key'
      IDEMPOTENCY_MAX_LENGTH = 128
      IDEMPOTENCY_MIN_LENGTH = 8
      IDEMPOTENCY_KEY_PATTERN_ECMA = '^[A-Za-z0-9_-]{8,128}$'
      IDEMPOTENCY_KEY_REGEX = '\\A[\\-0-9A-Z_a-z]{8,128}\\z'
      IDEMPOTENCY_REPLAYED_HEADER = 'Idempotent-Replayed'
      IDEMPOTENCY_WINDOW_SECONDS = 86400
      IDENTITY_TOKEN_ALGORITHM = 'HMAC-SHA512'
      IDENTITY_TOKEN_DEFAULT_TTL_SECONDS = 600
      IDENTITY_TOKEN_FORMAT = 'v2.<expiry unix seconds>.<hex HMAC-SHA512 of "<identifier>:<consent point token>:<expiry>">'
      IDENTITY_TOKEN_TTL_SECONDS_MAX = 3600
      IDENTITY_TOKEN_TTL_SECONDS_MIN = 1
      IDENTITY_TOKEN_VERSION = 'v2'
      INBOUND_MAX_BODY_BYTES = 131072
      SIGNATURE_ALGORITHM = 'HMAC-SHA256'
      SIGNATURE_HEADER = 'X-IQWorks-Signature'
      SIGNATURE_SCHEME = 't=<unix seconds>,v1=<hex HMAC-SHA256 of "<t>.<raw body>">'
      SIGNATURE_TOLERANCE_SECONDS = 300
      WEBHOOK_CONTRACT_VERSION = '2026-09-10'
      WEBHOOK_EVENT_TYPES = ['consent.created', 'consent.updated', 'consent.withdrawn', 'dsr.created', 'dsr.status_changed', 'dsr.assigned', 'dsr.overdue'].freeze
      WEBHOOK_TEST_EVENT_TYPE = 'webhook.test'
      WEBHOOK_VERIFICATION_FAILURES = ['missing_signature', 'malformed_signature', 'timestamp_out_of_tolerance', 'signature_mismatch', 'invalid_payload'].freeze
    end
  end
end
