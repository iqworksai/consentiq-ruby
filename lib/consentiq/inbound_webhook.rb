# frozen_string_literal: true

require 'json'
require 'securerandom'
require 'time'

module ConsentIQ
  # Sends events to a ConsentIQ inbound webhook endpoint. Each request is signed afresh on every
  # attempt, and a resend keeps the same event_id, so ConsentIQ applies an event once however many
  # times it arrives.
  class InboundWebhook
    include SecretHolder

    # @param url [String] the endpoint URL from Settings > Inbound webhooks in ConsentIQ
    # @param secret [String] the endpoint's signing secret, shown once when it was created
    # @param http_options [Hash] +timeout+, +retries+, +base_delay+, +max_delay+ and +transport+, as
    #   {Client#initialize} takes them
    # @raise [ArgumentError] when the URL is not http(s) or the secret is empty
    def initialize(url:, secret:, **http_options)
      unless url.is_a?(String) && url.match?(%r{\Ahttps?://})
        raise ArgumentError, 'url must be the endpoint URL from ConsentIQ, starting with https://'
      end

      Signature.require_secret(secret)
      @url = url
      @secret = secret
      @http = HTTPClient.new(**http_options)
    end

    # Records consent the person gave in one of your own systems.
    #
    # @param identifier [Hash, Generated::InboundIdentifier] such as +{ type: 'email', value: 'person@example.com' }+
    # @param decisions [Hash{String => Boolean}] consent item ID to true (granted) or false (withdrawn)
    # @param event_id [String, nil] your own ID for this event; a resend with the same ID is ignored
    # @param occurred_at [Time, String, nil] defaults to now
    # @return [InboundResult]
    def assert_consent(identifier:, decisions:, event_id: nil, occurred_at: nil)
      consent(Generated::InboundEventType::CONSENT_ASSERTED, identifier, decisions, event_id, occurred_at)
    end

    # Records a withdrawal the person made in one of your own systems.
    #
    # @param (see #assert_consent)
    # @return [InboundResult]
    def withdraw_consent(identifier:, decisions:, event_id: nil, occurred_at: nil)
      consent(Generated::InboundEventType::CONSENT_WITHDRAWN, identifier, decisions, event_id, occurred_at)
    end

    # Closes a rights request that your own team fulfilled or rejected.
    #
    # @param request_id [String] the ID ConsentIQ shows for the request, such as DSR-0042
    # @param status [String] one of {Generated::InboundDsrStatus::ALL}
    # @param event_id [String, nil]
    # @param occurred_at [Time, String, nil]
    # @return [InboundResult]
    def update_dsr_status(request_id:, status:, event_id: nil, occurred_at: nil)
      deliver(Generated::InboundEvent.new(
                type: Generated::InboundEventType::DSR_STATUS_UPDATE,
                event_id: event_id || SecureRandom.uuid,
                occurred_at: iso(occurred_at),
                request_id: request_id,
                status: status
              ))
    end

    private

    def consent(type, identifier, decisions, event_id, occurred_at)
      deliver(Generated::InboundEvent.new(
                type: type,
                event_id: event_id || SecureRandom.uuid,
                occurred_at: iso(occurred_at),
                identifier: identifier,
                decisions: decisions
              ))
    end

    def deliver(event)
      body = JSON.generate(event.to_h)
      _, _, response = @http.send_request(
        method: Generated::Operations::SEND_INBOUND_EVENT.method,
        url: @url,
        body: body,
        model: Generated::InboundResponse,
        headers: -> { { SIGNATURE_HEADER.downcase => Signature.sign(body, @secret) } }
      )
      InboundResult.new(event_id: event.event_id, id: response.event_id, status: response.status,
                        duplicate: response.duplicate == true)
    end

    def inspect_details
      "url=#{@url.inspect}"
    end

    def iso(value)
      case value
      when nil then Time.now.utc.iso8601(3)
      when Time then value.getutc.iso8601(3)
      else value.to_s
      end
    end
  end
end
