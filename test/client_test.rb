# frozen_string_literal: true

require_relative 'test_helper'

class ClientTest < Minitest::Test
  include ResponseHelpers

  def setup_client(*steps, **options)
    transport = FakeTransport.new(*(steps.empty? ? [ok('consentId' => 'c1', 'proofHash' => 'p1')] : steps))
    defaults = { base_url: 'https://consent.example.com/', api_key: 'iqk_test', identity_secret: 'id-secret',
                 transport: transport, retries: 1, base_delay: 0.001, max_delay: 0.01 }
    client = ConsentIQ::Client.new(**defaults, **options)
    [client, transport]
  end

  def record_input(**extra)
    { token: 't', email: 'a@b.co', items: { 'i1' => true } }.merge(extra)
  end

  def test_requires_an_http_base_url
    assert_raises(ArgumentError) { ConsentIQ::Client.new(base_url: '') }
    assert_raises(ArgumentError) { ConsentIQ::Client.new(base_url: 'consent.example.com') }
    assert_raises(ArgumentError) { ConsentIQ::Client.new(base_url: nil) }
  end

  def test_drops_every_trailing_slash_and_keeps_the_rest
    client, transport = setup_client(ok(CONSENT_POINT), base_url: 'https://consent.example.com//base///')
    client.consent_points.get('t')
    assert_equal 'https://consent.example.com//base/api/public/consent-point/t', transport.calls[0][:url]
  end

  def test_reads_a_consent_point_with_and_without_a_language
    client, transport = setup_client(ok(CONSENT_POINT))
    point = client.consent_points.get('t/1')
    assert_instance_of ConsentIQ::Generated::ConsentPoint, point
    assert_equal 't', point.token
    assert_equal 'GET', transport.calls[0][:method]
    assert_equal 'https://consent.example.com/api/public/consent-point/t%2F1', transport.calls[0][:url]
    assert_nil transport.calls[0][:body]
    client.consent_points.get('t', lang: 'hi')
    assert_equal 'https://consent.example.com/api/public/consent-point/t?lang=hi', transport.calls[1][:url]
  end

  def test_record_posts_mode_api_with_the_key_and_a_generated_idempotency_key
    client, transport = setup_client
    result = client.consents.record(**record_input(items: { 'i1' => true, 'i2' => false }))
    assert_equal 'c1', result.consent_id
    assert_equal 'p1', result.proof_hash
    refute result.replayed?
    assert_nil result.consent
    call = transport.calls[0]
    assert_equal 'POST', call[:method]
    assert_equal 'https://consent.example.com/api/public/collect', call[:url]
    assert_equal 'Bearer iqk_test', call[:headers]['authorization']
    assert_equal 'application/json', call[:headers]['content-type']
    assert_match(%r{\Aconsentiq-ruby/}, call[:headers]['user-agent'])
    assert_match(/\A[0-9a-f-]{36}\z/, call[:headers]['idempotency-key'])
    assert_equal({ 'token' => 't', 'mode' => 'api', 'email' => 'a@b.co',
                   'consentItemConsents' => { 'i1' => true, 'i2' => false } }, transport.body)
  end

  def test_record_sends_every_optional_field_a_refusal_and_the_callers_key_and_reports_a_replay
    client, transport = setup_client(
      ok({ 'consentId' => 'c1', 'proofHash' => 'p1', 'consent' => CAPTURED },
         { 'idempotent-replayed' => 'true' })
    )
    result = client.consents.record(token: 't', phone: '9876543210', phone_country: 'IN', refusal: true,
                                    channel: 'ivr', evidence_ref: 'call-1', lang: 'hi', identity_token: 'v2.1.a',
                                    idempotency_key: 'order-12345')
    assert result.replayed?
    assert_equal 'api', result.consent.consent_method
    assert_equal 'order-12345', transport.headers['idempotency-key']
    assert_equal({ 'token' => 't', 'mode' => 'api', 'phone' => '9876543210', 'phoneCountry' => 'IN',
                   'refusal' => true, 'channel' => 'ivr', 'evidenceRef' => 'call-1', 'lang' => 'hi',
                   'identityToken' => 'v2.1.a' }, transport.body)
  end

  def test_record_retries_a_lost_answer_with_the_same_idempotency_key
    client, transport = setup_client(Errno::ECONNRESET.new, ok('consentId' => 'c1', 'proofHash' => 'p1'))
    assert_equal 'c1', client.consents.record(**record_input).consent_id
    keys = transport.calls.map { |c| c[:headers]['idempotency-key'] }
    assert_equal 2, keys.length
    assert_equal keys[0], keys[1]
  end

  def test_record_retries_5xx_and_429_with_the_same_key_honoring_retry_after
    client, transport = setup_client(
      answer(503, { 'errorCode' => 'SERVICE_UNAVAILABLE' }),
      answer(429, { 'errorCode' => 'RATE_LIMITED' }, { 'retry-after' => '0' }),
      ok('consentId' => 'c1', 'proofHash' => 'p1'),
      retries: 2
    )
    client.consents.record(**record_input(idempotency_key: 'order-12345'))
    keys = transport.calls.map { |c| c[:headers]['idempotency-key'] }
    assert_equal ['order-12345'] * 3, keys
  end

  def test_a_timeout_after_send_may_have_succeeded_and_carries_the_generated_key
    client, transport = setup_client(Net::ReadTimeout.new)
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'TIMEOUT', error.error_code
    assert_equal 0, error.status
    assert error.may_have_succeeded?
    assert_equal 2, transport.calls.length
    assert_equal transport.headers['idempotency-key'], error.idempotency_key
  end

  def test_a_network_failure_reads_as_network_error
    client, = setup_client(SocketError.new('getaddrinfo'))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'NETWORK_ERROR', error.error_code
    assert error.may_have_succeeded?
  end

  def test_maps_a_problem_body_and_does_not_retry_a_4xx
    client, transport = setup_client(
      answer(422, { 'success' => false, 'error' => 'Invalid', 'detail' => 'email is not valid',
                    'errorCode' => 'VALIDATION_ERROR', 'field' => 'email' })
    )
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input(idempotency_key: 'order-12345')) }
    assert_equal 422, error.status
    assert_equal 'VALIDATION_ERROR', error.error_code
    assert_equal 'email', error.field
    assert_equal 'email is not valid', error.message
    assert_equal 'order-12345', error.idempotency_key
    refute error.may_have_succeeded?
    assert_equal 1, transport.calls.length
  end

  def test_a_409_key_reused_is_refused_at_once
    client, transport = setup_client(
      answer(409, { 'errorCode' => 'CONFLICT', 'code' => 'idempotency_key_reused', 'error' => 'Key reused' })
    )
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 409, error.status
    assert_equal 'CONFLICT', error.error_code
    assert_equal ConsentIQ::Generated::ConflictCode::IDEMPOTENCY_KEY_REUSED, error.conflict_code
    refute error.may_have_succeeded?
    assert_equal 1, transport.calls.length
  end

  def test_a_409_in_progress_is_retried_and_may_have_succeeded
    in_progress = answer(409, { 'errorCode' => 'CONFLICT', 'code' => 'idempotency_in_progress' })
    client, transport = setup_client(in_progress)
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'idempotency_in_progress', error.conflict_code
    assert error.may_have_succeeded?
    assert_equal 2, transport.calls.length
  end

  def test_a_refusal_after_a_lost_answer_still_may_have_succeeded
    client, = setup_client(Net::ReadTimeout.new, answer(429, { 'errorCode' => 'RATE_LIMITED' }))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 429, error.status
    assert error.may_have_succeeded?
  end

  def test_a_non_json_answer
    client, = setup_client(answer(502, '<html>Bad gateway</html>'))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'HTTP_ERROR', error.error_code
    assert_equal 502, error.status
    assert error.may_have_succeeded?

    client, transport = setup_client(answer(200, 'OK'))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'INVALID_RESPONSE', error.error_code
    assert error.may_have_succeeded?
    assert_equal 1, transport.calls.length
  end

  def test_an_idempotency_key_with_a_trailing_newline_is_refused
    refute ConsentIQ.valid_idempotency_key?("order-12345\n")
    refute ConsentIQ.valid_idempotency_key?("order-12345\r\n")
    client, transport = setup_client
    assert_raises(ArgumentError) { client.consents.record(**record_input(idempotency_key: "order-12345\n")) }
    assert_empty transport.calls
  end

  def test_a_missing_path_parameter_is_refused
    client, transport = setup_client
    assert_raises(ArgumentError) { client.consent_points.get(nil) }
    assert_raises(ArgumentError) { client.consent_points.get('') }
    assert_empty transport.calls
  end

  def test_record_needs_an_api_key_well_formed_input_and_key
    client, = setup_client(api_key: nil)
    assert_raises(ArgumentError) { client.consents.record(**record_input) }
    client, transport = setup_client
    assert_raises(ArgumentError) { client.consents.record(**record_input(idempotency_key: 'bad key')) }
    assert_raises(ArgumentError) { client.consents.record(token: 't', items: {}) }
    assert_raises(ArgumentError) do
      client.consents.record(token: 't', email: 'a@b.co', phone: '+919876543210', items: {})
    end
    assert_raises(ArgumentError) { client.consents.record(token: 't', email: 'a@b.co') }
    assert_raises(ArgumentError) { client.consents.record(token: 't', email: 'a@b.co', items: {}, refusal: true) }
    assert_empty transport.calls
  end

  def test_status_signs_an_identity_token_with_the_identity_secret
    client, transport = setup_client(ok('skip' => true, 'consentId' => 'c9', 'redirectUrl' => 'https://r'))
    result = client.consents.status(token: 't', identifier: 'A@b.co')
    assert_equal ConsentIQ::ConsentStatusResult.new(skip: true, consent_id: 'c9', redirect_url: 'https://r'), result
    assert result.skip?
    assert_equal 'https://consent.example.com/api/public/consent-status', transport.calls[0][:url]
    assert_match(/\Av2\.\d+\.[0-9a-f]{128}\z/, transport.body['identityToken'])
    assert_equal 'A@b.co', transport.body['identifier']
    refute transport.headers.key?('idempotency-key')
    refute transport.headers.key?('authorization')
  end

  def test_status_asks_for_a_signed_redirect_only_when_given_one
    client, transport = setup_client(ok('skip' => false))
    client.consents.status(token: 't', identifier: 'a@b.co', redirect: 'https://shop.example.com/next')
    assert_equal 'https://shop.example.com/next', transport.body['redirect']
    client.consents.status(token: 't', identifier: 'a@b.co')
    refute transport.body(1).key?('redirect')
  end

  def test_status_sends_a_given_token_as_is_and_reads_a_bare_answer
    client, transport = setup_client(ok('skip' => false), identity_secret: nil)
    result = client.consents.status(token: 't', identifier: 'a@b.co', identity_token: 'v2.9.x')
    assert_equal ConsentIQ::ConsentStatusResult.new(skip: false), result
    assert_equal 'v2.9.x', transport.body['identityToken']
  end

  def test_status_needs_a_secret_or_a_token
    client, = setup_client(identity_secret: nil)
    assert_raises(ArgumentError) { client.consents.status(token: 't', identifier: 'a@b.co') }
    client, = setup_client(identity_secret: '')
    assert_raises(ArgumentError) { client.consents.status(token: 't', identifier: 'a@b.co') }
  end

  def test_the_inbound_webhook_shares_the_clients_transport
    client, transport = setup_client(answer(200, { 'success' => true, 'event_id' => 'iq_1', 'status' => 'accepted' }))
    hook = client.inbound_webhook(url: 'https://consent.example.com/api/public/webhooks/in/x', secret: 's')
    hook.update_dsr_status(request_id: 'DSR-1', status: 'Completed')
    assert_equal 'https://consent.example.com/api/public/webhooks/in/x', transport.calls[0][:url]
  end

  def test_the_default_transport_is_shared_too
    client = ConsentIQ::Client.new(base_url: 'https://consent.example.com')
    hook = client.inbound_webhook(url: 'https://consent.example.com/in', secret: 's')
    client_transport = client.instance_variable_get(:@http_options)[:transport]
    assert_instance_of ConsentIQ::NetHTTPTransport, client_transport
    assert_same client_transport, hook.instance_variable_get(:@http).instance_variable_get(:@transport)
  end

  def test_the_readme_names_the_spec_and_contract_versions
    readme = File.read(File.expand_path('../README.md', __dir__))
    assert_includes readme, "API version #{ConsentIQ::Generated::Protocol::API_VERSION}"
    assert_includes readme, "webhook contract #{ConsentIQ::WEBHOOK_CONTRACT_VERSION}"
  end

  def test_inspect_never_shows_a_secret
    client, = setup_client(api_key: 'iqk_live_abcdef', identity_secret: 'identity-xyz')
    hook = client.inbound_webhook(url: 'https://consent.example.com/in', secret: 'inbound-xyz')
    [client, client.consents, client.consent_points, hook].each do |object|
      shown = [object.inspect, PP.pp(object, +''), object.to_s]
      shown.each do |text|
        refute_match(/iqk_live_abcdef|identity-xyz|inbound-xyz/, text)
      end
    end
    assert_includes client.inspect, 'https://consent.example.com/'
  end

  def test_marshal_and_yaml_refuse_an_object_holding_a_secret
    client, = setup_client(api_key: 'iqk_live_abcdef', identity_secret: 'identity-xyz')
    hook = client.inbound_webhook(url: 'https://consent.example.com/in', secret: 'inbound-xyz')
    [client, client.consents, hook].each do |object|
      assert_raises(TypeError) { Marshal.dump(object) }
      assert_raises(TypeError) { YAML.dump(object) }
    end
  end

  def test_an_api_key_with_a_line_break_is_refused
    ["iqk_a\r\nX-Evil: 1", "iqk_a\n"].each do |key|
      assert_raises(ArgumentError) { ConsentIQ::Client.new(base_url: 'https://consent.example.com', api_key: key) }
    end
  end

  def test_retries_must_be_zero_or_more_and_zero_sends_once
    assert_raises(ArgumentError) { ConsentIQ::Client.new(base_url: 'https://consent.example.com', retries: -1) }
    client, transport = setup_client(Errno::ECONNRESET.new, retries: 0)
    assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 1, transport.calls.length
  end

  def test_a_lost_answer_keeps_its_cause
    client, = setup_client(Errno::ECONNRESET.new)
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_instance_of Errno::ECONNRESET, error.cause
  end

  def test_an_exception_that_is_not_a_network_failure_passes_through_untouched
    client, transport = setup_client(NoMethodError.new('bug in a custom transport'))
    assert_raises(NoMethodError) { client.consents.record(**record_input) }
    assert_equal 1, transport.calls.length
  end

  def test_a_redirect_is_refused_and_not_followed
    client, transport = setup_client(answer(302, '', { 'location' => 'https://elsewhere.example.com/collect' }))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 302, error.status
    assert_equal 'HTTP_ERROR', error.error_code
    assert_equal 1, transport.calls.length
  end

  def test_a_2xx_missing_a_required_field_is_invalid_and_not_retried
    client, transport = setup_client(ok('proofHash' => 'p1'))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'INVALID_RESPONSE', error.error_code
    assert_match(/consentId/, error.message)
    assert error.may_have_succeeded?
    assert_equal 1, transport.calls.length

    client, = setup_client(ok)
    error = assert_raises(ConsentIQ::Error) { client.consents.status(token: 't', identifier: 'a@b.co') }
    assert_equal 'INVALID_RESPONSE', error.error_code
  end

  def test_a_consent_point_missing_a_required_field_is_invalid
    client, transport = setup_client(ok(CONSENT_POINT.except('dir')))
    error = assert_raises(ConsentIQ::Error) { client.consent_points.get('t') }
    assert_equal 'INVALID_RESPONSE', error.error_code
    assert_match(/ConsentPoint\.dir/, error.message)
    assert error.may_have_succeeded?
    assert_equal 1, transport.calls.length
  end

  def test_a_nested_model_missing_a_required_field_is_invalid
    languages = [{ 'code' => 'en' }]
    client, = setup_client(ok(CONSENT_POINT.merge('languages' => languages)))
    error = assert_raises(ConsentIQ::Error) { client.consent_points.get('t') }
    assert_match(/ConsentPoint\.languages\[0\]\.isRtl/, error.message)

    content = CONSENT_POINT['content'].merge('consentItems' => [ITEM.except('label')])
    client, = setup_client(ok(CONSENT_POINT.merge('content' => content)))
    error = assert_raises(ConsentIQ::Error) { client.consent_points.get('t') }
    assert_match(/ConsentPoint\.content\.consentItems\[0\]\.label/, error.message)
  end

  def test_a_null_in_a_never_null_required_field_is_invalid_and_not_retried
    client, transport = setup_client(ok({ 'consentId' => nil, 'proofHash' => 'p1' }))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'INVALID_RESPONSE', error.error_code
    assert_match(/CollectResponse\.consentId/, error.message)
    assert error.may_have_succeeded?
    assert_equal 1, transport.calls.length

    client, transport = setup_client(ok(CONSENT_POINT.merge('dir' => nil)))
    error = assert_raises(ConsentIQ::Error) { client.consent_points.get('t') }
    assert_equal 'INVALID_RESPONSE', error.error_code
    assert_match(/ConsentPoint\.dir/, error.message)
    assert error.may_have_succeeded?
    assert_equal 1, transport.calls.length
  end

  def test_a_null_in_a_nested_never_null_field_is_invalid
    client, = setup_client(ok(CONSENT_POINT.merge('languages' => [{ 'code' => 'en', 'isRtl' => nil }])))
    error = assert_raises(ConsentIQ::Error) { client.consent_points.get('t') }
    assert_match(/ConsentPoint\.languages\[0\]\.isRtl/, error.message)

    content = CONSENT_POINT['content'].merge('consentItems' => [ITEM.merge('label' => nil)])
    client, = setup_client(ok(CONSENT_POINT.merge('content' => content)))
    error = assert_raises(ConsentIQ::Error) { client.consent_points.get('t') }
    assert_match(/ConsentPoint\.content\.consentItems\[0\]\.label/, error.message)

    consent = CAPTURED.merge('decisions' => nil)
    client, = setup_client(ok({ 'consentId' => 'c1', 'proofHash' => 'p1', 'consent' => consent }))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'INVALID_RESPONSE', error.error_code
    assert_match(/consent\.decisions/, error.message)
  end

  def test_an_answer_that_does_not_fit_its_model_is_invalid
    [CONSENT_POINT.merge('branding' => 'x'), CONSENT_POINT.merge('consentItems' => 'x')].each do |body|
      client, transport = setup_client(ok(body))
      error = assert_raises(ConsentIQ::Error) { client.consent_points.get('t') }
      assert_equal 'INVALID_RESPONSE', error.error_code
      assert_equal 1, transport.calls.length
    end
  end

  def test_a_nullable_required_field_may_be_null
    client, = setup_client(ok({ 'consentId' => 'c1', 'proofHash' => 'p1', 'consent' => CAPTURED }))
    assert_nil client.consents.record(**record_input).consent.geo_country
  end

  def test_an_answer_too_large_is_invalid_and_not_retried
    client, transport = setup_client(ConsentIQ::ResponseTooLargeError.new('too large'))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 'INVALID_RESPONSE', error.error_code
    assert_equal 1, transport.calls.length
  end

  def test_an_oversized_error_answer_keeps_its_status_and_is_retried_by_it
    too_large = ConsentIQ::ResponseTooLargeError.new('too large', status: 503, headers: { 'retry-after' => '0' })
    client, transport = setup_client(too_large, ok('consentId' => 'c1', 'proofHash' => 'p1'))
    assert_equal 'c1', client.consents.record(**record_input).consent_id
    assert_equal 2, transport.calls.length

    client, = setup_client(ConsentIQ::ResponseTooLargeError.new('too large', status: 400, headers: {}))
    error = assert_raises(ConsentIQ::Error) { client.consents.record(**record_input) }
    assert_equal 400, error.status
    assert_equal 'HTTP_ERROR', error.error_code
  end

  def test_retry_after_takes_only_whole_seconds_or_an_http_date
    http = ConsentIQ::HTTPClient.new
    { '3' => 3, ' 3 ' => 3, '0' => 0, '1.5' => nil, '-1' => nil, '+2' => nil, '1e3' => nil, '' => nil }
      .each do |value, seconds|
        result = http.__send__(:retry_after_seconds, { 'retry-after' => value })
        seconds.nil? ? assert_nil(result, value.inspect) : assert_equal(seconds, result, value.inspect)
      end
  end

  def test_retry_after_as_an_http_date_is_honored_and_capped
    http = ConsentIQ::HTTPClient.new(max_delay: 5)
    later = (Time.now + 3).httpdate
    seconds = http.__send__(:retry_after_seconds, { 'retry-after' => later })
    assert_includes 1.0..3.0, seconds
    assert_equal 0, http.__send__(:retry_after_seconds, { 'retry-after' => (Time.now - 60).httpdate })
    assert_nil http.__send__(:retry_after_seconds, { 'retry-after' => 'soon' })
    assert_equal 5, http.__send__(:backoff, 0, http.__send__(:retry_after_seconds, { 'retry-after' => '3600' }))
  end
end
