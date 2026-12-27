# frozen_string_literal: true

# Protocol constants, read from the generated layer so they always match the server.
module ConsentIQ
  # The header ConsentIQ signs webhooks with.
  SIGNATURE_HEADER = Generated::Protocol::SIGNATURE_HEADER
  # How far, in seconds, a webhook's signature timestamp may be from now.
  SIGNATURE_TOLERANCE_SECONDS = Generated::Protocol::SIGNATURE_TOLERANCE_SECONDS
  # The header that makes a consent save safe to repeat.
  IDEMPOTENCY_HEADER = Generated::Protocol::IDEMPOTENCY_HEADER
  # Set to "true" on an answer replayed from an earlier save with the same idempotency key.
  IDEMPOTENCY_REPLAYED_HEADER = Generated::Protocol::IDEMPOTENCY_REPLAYED_HEADER
  # The longest an identity token may stay valid, in seconds.
  IDENTITY_TOKEN_MAX_TTL_SECONDS = Generated::Protocol::IDENTITY_TOKEN_TTL_SECONDS_MAX
  # The shortest an identity token may stay valid, in seconds.
  IDENTITY_TOKEN_MIN_TTL_SECONDS = Generated::Protocol::IDENTITY_TOKEN_TTL_SECONDS_MIN
  # The version of the webhook payloads this SDK reads.
  WEBHOOK_CONTRACT_VERSION = Generated::Protocol::WEBHOOK_CONTRACT_VERSION
  # Every event type ConsentIQ sends to a webhook subscription.
  WEBHOOK_EVENT_TYPES = Generated::Protocol::WEBHOOK_EVENT_TYPES
  # The type of the test event sent from ConsentIQ's settings.
  WEBHOOK_TEST_EVENT_TYPE = Generated::Protocol::WEBHOOK_TEST_EVENT_TYPE
  # Every event type an inbound webhook endpoint accepts.
  INBOUND_EVENT_TYPES = Generated::InboundEventType::ALL
  # The channels a server may record consent from.
  SERVER_CHANNELS = Generated::ServerChannel::ALL
  # Every errorCode the API sends.
  ERROR_CODES = Generated::ErrorCode::ALL

  # Every idempotency key ConsentIQ accepts, anchored to the whole string.
  IDEMPOTENCY_KEY_PATTERN = Regexp.new(Generated::Protocol::IDEMPOTENCY_KEY_REGEX)
  # Why a webhook did not verify: the values {WebhookVerificationError#reason} takes.
  WebhookVerificationFailure = Generated::WebhookVerificationFailure

  # @param key [String]
  # @return [Boolean] true when ConsentIQ accepts the key as an Idempotency-Key
  def self.valid_idempotency_key?(key)
    key.is_a?(String) && IDEMPOTENCY_KEY_PATTERN.match?(key)
  end
end
