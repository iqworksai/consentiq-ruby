# frozen_string_literal: true

require_relative 'consentiq/version'
require_relative 'consentiq/generated/enums'
require_relative 'consentiq/generated/models'
require_relative 'consentiq/generated/operations'
require_relative 'consentiq/generated/protocol'
require_relative 'consentiq/constants'
require_relative 'consentiq/errors'
require_relative 'consentiq/secret_holder'
require_relative 'consentiq/signature'
require_relative 'consentiq/verified_webhook'
require_relative 'consentiq/identity'
require_relative 'consentiq/response_model'
require_relative 'consentiq/http'
require_relative 'consentiq/results'
require_relative 'consentiq/inbound_webhook'
require_relative 'consentiq/client'

# Server-side Ruby SDK for ConsentIQ: record consent, check existing consent, send inbound events and
# verify the webhooks ConsentIQ sends.
module ConsentIQ
  class << self
    # Normalizes an identifier the way ConsentIQ does before it checks a token, and refuses one the
    # server would refuse. An email is trimmed and lowercased, and must be a single address with a dot
    # in its domain. A phone number must already carry its country code, because the server's own
    # phone parsing cannot be reproduced here and a guess would sign a token the server refuses.
    #
    # @param identifier [String] an email, or a phone number in E.164 form such as +919876543210
    # @return [String] the normalized identifier
    # @raise [ArgumentError] when ConsentIQ would refuse the identifier
    def normalize_identifier(identifier)
      Identity.normalize(identifier)
    end

    # Signs a v2 identity token:
    # +v2.<expiry>.<hex HMAC-SHA512 of "<identifier>:<consent point token>:<expiry>">+.
    #
    # @param identifier [String] the person's email, or phone number in E.164 form
    # @param consent_point_token [String] the consent point token of the consent page
    # @param secret [String] the property's identity secret, from its Credentials in ConsentIQ
    # @param ttl_seconds [Integer] how long the token stays valid, 1 to 3600 seconds
    # @param now [Integer, nil] Unix seconds to count the expiry from; defaults to now
    # @return [String]
    # @raise [ArgumentError] when the secret is empty, the identifier is refused or the TTL is out of range
    def sign_identity_token(identifier:, consent_point_token:, secret:, ttl_seconds: Identity::DEFAULT_TTL_SECONDS,
                            now: nil)
      Identity.sign(identifier: identifier, consent_point_token: consent_point_token, secret: secret,
                    ttl_seconds: ttl_seconds, now: now)
    end

    # The +X-IQWorks-Signature+ value for a body: +t=<unix seconds>,v1=<hex HMAC-SHA256 of "<t>.<body>">+.
    #
    # @param raw_body [String] the exact bytes that will be sent
    # @param secret [String] the signing secret
    # @param timestamp [Integer, nil] Unix seconds; defaults to now
    # @return [String]
    # @raise [ArgumentError] when the secret is empty
    def sign_webhook_payload(raw_body, secret, timestamp: nil)
      Signature.sign(raw_body, secret, timestamp: timestamp)
    end

    # Checks a webhook from ConsentIQ against its subscription's signing secret and returns the parsed
    # event. Pass the raw request body: the signature covers those exact bytes, so a body parsed and
    # re-serialized first will not verify.
    #
    # @param raw_body [String] the request body as received
    # @param headers [Hash, #[]] the request headers; a Rack env works too. A header sent more than once
    #   (an Array value, or keys differing only in case) is read as its values joined with ", ".
    # @param secret [String] the subscription's signing secret
    # @param tolerance_seconds [Integer] how far the signature timestamp may be from now
    # @param now [Integer, nil] Unix seconds to check the timestamp against; defaults to now
    # @return [VerifiedWebhook]
    # @raise [ArgumentError] when the secret is empty or the tolerance is not a whole number of seconds
    # @raise [WebhookVerificationError] when the webhook does not verify
    def verify_webhook(raw_body, headers, secret, tolerance_seconds: SIGNATURE_TOLERANCE_SECONDS, now: nil)
      Signature.verify(raw_body, headers, secret, tolerance_seconds: tolerance_seconds, now: now)
    end
  end
end
