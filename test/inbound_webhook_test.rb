# frozen_string_literal: true

require_relative 'test_helper'

class InboundWebhookTest < Minitest::Test
  include ResponseHelpers

  URL = 'https://consent.example.com/api/public/webhooks/in/ep_1'
  SECRET = 'inbound-secret'

  def endpoint(*steps)
    transport = FakeTransport.new(*steps)
    [ConsentIQ::InboundWebhook.new(url: URL, secret: SECRET, transport: transport, retries: 1, base_delay: 0.001),
     transport]
  end

  def test_asserts_consent_signed_with_the_endpoint_secret
    hook, transport = endpoint(answer(202, { 'success' => true, 'event_id' => 'iq_1', 'status' => 'accepted' }))
    result = hook.assert_consent(identifier: { type: 'email', value: 'a@b.co' }, decisions: { 'i1' => true },
                                 event_id: 'crm-1', occurred_at: Time.utc(2026, 1, 2, 3, 4, 5))
    expected = ConsentIQ::InboundResult.new(event_id: 'crm-1', id: 'iq_1', status: 'accepted', duplicate: false)
    assert_equal expected, result
    call = transport.calls[0]
    assert_equal 'POST', call[:method]
    assert_equal URL, call[:url]
    assert_equal({ 'type' => 'consent.asserted', 'event_id' => 'crm-1', 'occurred_at' => '2026-01-02T03:04:05.000Z',
                   'identifier' => { 'type' => 'email', 'value' => 'a@b.co' }, 'decisions' => { 'i1' => true } },
                 transport.body)
    signature = call[:headers]['x-iqworks-signature']
    assert ConsentIQ.verify_webhook(call[:body], { 'x-iqworks-signature' => signature }, SECRET)
  end

  def test_a_resend_keeps_the_event_id_and_signs_afresh
    signatures = []
    hook, transport = endpoint(
      lambda { |req|
        signatures << req[:headers]['x-iqworks-signature']
        Errno::ECONNREFUSED.new
      },
      lambda { |req|
        signatures << req[:headers]['x-iqworks-signature']
        answer(200, { 'success' => true, 'event_id' => 'iq_2', 'status' => 'ignored', 'duplicate' => true })
      }
    )
    identifier = ConsentIQ::Generated::InboundIdentifier.new(type: 'phone', value: '+919876543210')
    result = hook.withdraw_consent(identifier: identifier, decisions: { 'i1' => false })
    assert result.duplicate?
    ids = [transport.body(0), transport.body(1)].map { |b| b['event_id'] }
    assert_equal ids[0], ids[1]
    assert_equal ids[0], result.event_id
    assert_equal 'consent.withdrawn', transport.body['type']
    assert_equal({ 'type' => 'phone', 'value' => '+919876543210' }, transport.body['identifier'])
    assert_equal 2, signatures.compact.length
  end

  def test_updates_a_dsr_status
    hook, transport = endpoint(answer(200, { 'success' => true, 'event_id' => 'iq_3', 'status' => 'applied' }))
    occurred = Time.new(2026, 1, 2, 8, 34, 5, '+05:30')
    hook.update_dsr_status(request_id: 'DSR-0042', status: 'Completed', occurred_at: occurred)
    body = transport.body
    assert_equal 'dsr.status_update', body['type']
    assert_equal 'DSR-0042', body['request_id']
    assert_equal 'Completed', body['status']
    assert_equal '2026-01-02T03:04:05.000Z', body['occurred_at']
    assert_equal '+05:30', occurred.strftime('%:z')
    assert_match(/\A\h{8}-/, body['event_id'])
  end

  def test_needs_an_http_url
    assert_raises(ArgumentError) { ConsentIQ::InboundWebhook.new(url: 'consent.example.com', secret: SECRET) }
  end
end
