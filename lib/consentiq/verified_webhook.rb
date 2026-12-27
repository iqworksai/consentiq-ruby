# frozen_string_literal: true

module ConsentIQ
  # A webhook that verified. Read it through the predicates and typed accessors, or take the decoded
  # JSON with {#to_h}. A typed accessor for a different kind of event returns nil.
  class VerifiedWebhook
    # @api private
    EVENT_CLASSES = (Generated::Protocol::WEBHOOK_EVENT_TYPES + [Generated::Protocol::WEBHOOK_TEST_EVENT_TYPE])
                    .to_h { |type| [type, "#{type.split(/[._]/).map(&:capitalize).join}Event"] }
                    .select { |_, name| Generated.const_defined?(name, false) }
                    .transform_values { |name| Generated.const_get(name, false) }
                    .freeze

    # @return [String] the event type, such as consent.created
    attr_reader :type
    # @return [String, nil] the event id; the same on every retry, so a receiver can drop duplicates
    attr_reader :id

    # @api private
    def initialize(event)
      @event = event
      @type = event['type']
      @id = event['id']
    end

    # @return [Boolean] true for a consent.* event
    def consent_event?
      @type.start_with?('consent.')
    end

    # @return [Boolean] true for a dsr.* event
    def dsr_event?
      @type.start_with?('dsr.')
    end

    # @return [Boolean] true for the test event sent from ConsentIQ's settings
    def test_event?
      @type == WEBHOOK_TEST_EVENT_TYPE
    end

    # @return [Generated::ConsentWebhookEvent, nil]
    def consent_event
      Generated::ConsentWebhookEvent.from_h(@event) if consent_event?
    end

    # @return [Generated::DsrWebhookEvent, nil]
    def dsr_event
      Generated::DsrWebhookEvent.from_h(@event) if dsr_event?
    end

    # @return [Generated::WebhookTestEvent, nil]
    def test_event
      Generated::WebhookTestEvent.from_h(@event) if test_event?
    end

    # The model for this exact type, such as {Generated::ConsentCreatedEvent}; nil for a type this
    # version of the SDK does not know.
    #
    # @return [Object, nil]
    def typed_event
      EVENT_CLASSES[@type]&.from_h(@event)
    end

    # The envelope every event shares, whatever its type.
    #
    # @return [Generated::WebhookEvent]
    def envelope
      Generated::WebhookEvent.from_h(@event)
    end

    # @return [Hash] the decoded JSON, with string keys
    def to_h
      @event.dup
    end

    # @param key [String]
    # @return [Object, nil] a top-level field of the decoded JSON
    def [](key)
      @event[key]
    end
  end
end
