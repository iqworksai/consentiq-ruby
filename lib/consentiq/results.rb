# frozen_string_literal: true

module ConsentIQ
  # What consents.record returns.
  #
  # @!attribute [r] consent_id
  #   @return [String]
  # @!attribute [r] proof_hash
  #   @return [String]
  # @!attribute [r] replayed
  #   @return [Boolean] true when ConsentIQ answered from an earlier save with the same idempotency key
  # @!attribute [r] consent
  #   @return [Generated::CapturedConsent, nil] what was recorded; left out of a replayed answer
  RecordConsentResult = Struct.new(:consent_id, :proof_hash, :replayed, :consent, keyword_init: true) do
    alias_method :replayed?, :replayed
  end

  # What consents.status returns.
  #
  # @!attribute [r] skip
  #   @return [Boolean] true when the person already consented and need not be asked again
  # @!attribute [r] consent_id
  #   @return [String, nil]
  # @!attribute [r] redirect_url
  #   @return [String, nil] the signed redirect, when one was asked for and skip is true
  ConsentStatusResult = Struct.new(:skip, :consent_id, :redirect_url, keyword_init: true) do
    alias_method :skip?, :skip
  end

  # What an inbound webhook endpoint returns for an event.
  #
  # @!attribute [r] event_id
  #   @return [String] the event ID sent, yours or the generated one
  # @!attribute [r] id
  #   @return [String] ConsentIQ's own ID for the event
  # @!attribute [r] status
  #   @return [String] one of {Generated::InboundStatus::ALL}
  # @!attribute [r] duplicate
  #   @return [Boolean]
  InboundResult = Struct.new(:event_id, :id, :status, :duplicate, keyword_init: true) do
    alias_method :duplicate?, :duplicate
  end
end
