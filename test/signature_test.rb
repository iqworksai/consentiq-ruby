# frozen_string_literal: true

require_relative 'test_helper'

class SignatureTest < Minitest::Test
  SECRET = 'whsec_test'
  BODY = '{"id":"evt_1","type":"consent.created","data":{}}'
  NOW = 1_800_000_000

  def header
    ConsentIQ.sign_webhook_payload(BODY, SECRET, timestamp: NOW)
  end

  def verify(body, signed = nil)
    signed ||= ConsentIQ.sign_webhook_payload(body, SECRET, timestamp: NOW)
    ConsentIQ.verify_webhook(body, { 'x-iqworks-signature' => signed }, SECRET, now: NOW)
  end

  def test_returns_a_verified_webhook
    event = ConsentIQ.verify_webhook(BODY, { 'X-IQWorks-Signature' => header }, SECRET, now: NOW)
    assert_instance_of ConsentIQ::VerifiedWebhook, event
    assert_equal 'consent.created', event.type
    assert_equal 'evt_1', event.id
    assert_equal 'evt_1', event['id']
    assert_equal JSON.parse(BODY), event.to_h
    assert event.consent_event?
    refute event.dsr_event?
    refute event.test_event?
    assert_instance_of ConsentIQ::Generated::ConsentCreatedEvent, event.typed_event
    assert_instance_of ConsentIQ::Generated::ConsentWebhookEvent, event.consent_event
    assert_nil event.dsr_event
    assert_nil event.test_event
  end

  def test_the_consent_model_keeps_unknown_fields
    body = '{"type":"consent.created","id":"evt_2","data":{"consent_record_id":"r1","new_field":1},"extra":true}'
    event = verify(body).consent_event
    assert_equal 'r1', event.data.consent_record_id
    assert_equal({ 'new_field' => 1 }, event.data.additional_properties)
    assert_equal({ 'extra' => true }, event.additional_properties)
  end

  def test_a_dsr_event
    event = verify('{"type":"dsr.status_changed","id":"evt_4","data":{"request_id":"DSR-0042"}}')
    assert event.dsr_event?
    assert_equal 'DSR-0042', event.dsr_event.data.request_id
    assert_instance_of ConsentIQ::Generated::DsrStatusChangedEvent, event.typed_event
    assert_nil event.consent_event
  end

  def test_the_test_event_and_the_generic_envelope
    event = verify('{"type":"webhook.test","id":"evt_3","data":{"note":"hello"}}')
    assert event.test_event?
    assert_equal ConsentIQ::WEBHOOK_TEST_EVENT_TYPE, event.test_event.type
    assert_instance_of ConsentIQ::Generated::WebhookTestEvent, event.typed_event
    assert_equal 'evt_3', event.envelope.id
  end

  def test_an_unknown_type_still_verifies
    event = verify('{"type":"consent.archived","id":"evt_5"}')
    assert event.consent_event?
    assert_nil event.typed_event
    assert_equal 'evt_5', event.envelope.id
  end

  def test_the_typed_event_map_covers_every_event_type
    expected = ConsentIQ::WEBHOOK_EVENT_TYPES + [ConsentIQ::WEBHOOK_TEST_EVENT_TYPE]
    assert_equal expected.sort, ConsentIQ::VerifiedWebhook::EVENT_CLASSES.keys.sort
  end

  def test_reads_the_header_from_a_rack_env_symbol_keys_arrays_and_header_objects
    assert ConsentIQ.verify_webhook(BODY, { 'HTTP_X_IQWORKS_SIGNATURE' => header }, SECRET, now: NOW)
    assert ConsentIQ.verify_webhook(BODY, { 'x-iqworks-signature': header }, SECRET, now: NOW)
    assert ConsentIQ.verify_webhook(BODY, { 'x-iqworks-signature' => [header] }, SECRET, now: NOW)
    headers_object = Object.new
    signed = header
    headers_object.define_singleton_method(:[]) { |name| name == ConsentIQ::SIGNATURE_HEADER ? signed : nil }
    assert ConsentIQ.verify_webhook(BODY, headers_object, SECRET, now: NOW)
  end

  def test_verifies_the_raw_bytes_of_a_binary_body
    body = '{"type":"dsr.created","name":"Zoë"}'
    signed = ConsentIQ.sign_webhook_payload(body, SECRET, timestamp: NOW)
    event = ConsentIQ.verify_webhook(body.b, { 'x-iqworks-signature' => signed }, SECRET, now: NOW)
    assert_equal 'Zoë', event['name']
    assert event.dsr_event?
  end

  def test_a_v1_of_the_wrong_length_is_ignored
    error = assert_raises(ConsentIQ::WebhookVerificationError) { verify(BODY, "#{header}0") }
    assert_equal ConsentIQ::WebhookVerificationFailure::MALFORMED_SIGNATURE, error.reason
    assert verify(BODY, "#{header},v1=abc")
  end

  def test_headers_sent_twice_are_joined
    t_part, v1_part = header.split(',')
    assert ConsentIQ.verify_webhook(BODY, { 'X-IQWorks-Signature' => t_part, 'x-iqworks-signature' => v1_part },
                                    SECRET, now: NOW)
  end

  def test_refuses_a_bad_tolerance
    [-1, 1.5, '300'].each do |tolerance|
      assert_raises(ArgumentError) do
        ConsentIQ.verify_webhook(BODY, { 'x-iqworks-signature' => header }, SECRET, tolerance_seconds: tolerance)
      end
    end
  end

  def test_nil_headers_are_a_missing_signature
    error = assert_raises(ConsentIQ::WebhookVerificationError) { ConsentIQ.verify_webhook(BODY, nil, SECRET) }
    assert_equal ConsentIQ::WebhookVerificationFailure::MISSING_SIGNATURE, error.reason
  end

  def test_refuses_an_empty_secret_everywhere
    [nil, ''].each do |secret|
      assert_raises(ArgumentError) { ConsentIQ.sign_webhook_payload(BODY, secret) }
      assert_raises(ArgumentError) { ConsentIQ.verify_webhook(BODY, { 'x-iqworks-signature' => header }, secret) }
      assert_raises(ArgumentError) do
        ConsentIQ.sign_identity_token(identifier: 'a@b.co', consent_point_token: 't', secret: secret)
      end
      assert_raises(ArgumentError) do
        ConsentIQ::InboundWebhook.new(url: 'https://consent.example.com/in', secret: secret)
      end
    end
  end

  def test_defaults_the_timestamp_to_now
    assert_match(/\At=\d+,v1=\h{64}\z/, ConsentIQ.sign_webhook_payload(BODY, SECRET))
    fresh = ConsentIQ.sign_webhook_payload(BODY, SECRET)
    assert ConsentIQ.verify_webhook(BODY, { 'x-iqworks-signature' => fresh }, SECRET)
  end
end

class IdentityTest < Minitest::Test
  def test_signs_with_the_default_ttl
    token = ConsentIQ.sign_identity_token(identifier: ' A@B.co ', consent_point_token: 't', secret: 's', now: 100)
    mac = OpenSSL::HMAC.hexdigest('SHA512', 's', 'a@b.co:t:700')
    assert_equal "v2.700.#{mac}", token
  end

  def test_refuses_a_ttl_out_of_range
    [0, 3601, 1.5, '60'].each do |ttl|
      assert_raises(ArgumentError) do
        ConsentIQ.sign_identity_token(identifier: 'a@b.co', consent_point_token: 't', secret: 's', ttl_seconds: ttl)
      end
    end
  end

  def test_refuses_a_non_string_identifier
    assert_raises(ArgumentError) { ConsentIQ.normalize_identifier(nil) }
  end

  def test_an_email_at_the_length_limit
    local = 'a' * 64
    email = "#{local}@#{'b' * (254 - 64 - 1 - 3)}.co"
    assert_equal 254, email.length
    assert_equal email, ConsentIQ.normalize_identifier(email)
    assert_raises(ArgumentError) { ConsentIQ.normalize_identifier("a#{email}") }
  end
end
