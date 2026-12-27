# frozen_string_literal: true

require_relative 'test_helper'

# Asserts every case in the shared conformance vectors. CI checks them out beside this repo; set
# CONSENTIQ_SDK_VECTORS to point at another copy. A missing file fails rather than skips.
class VectorsTest < Minitest::Test
  PATH = ENV.fetch('CONSENTIQ_SDK_VECTORS') do
    File.expand_path('../consentiq-sdk-tests/vectors/vectors.json', __dir__)
  end

  def self.vectors
    @vectors ||= JSON.parse(File.read(PATH))
  rescue Errno::ENOENT
    raise "Conformance vectors not found at #{PATH}: " \
          'check out iqworksai/consentiq-sdk-tests or set CONSENTIQ_SDK_VECTORS'
  end

  def vectors
    self.class.vectors
  end

  def test_vectors_file_is_a_known_version
    assert_equal 1, vectors['version']
  end

  # Pinned so a vectors file that lost cases cannot pass silently.
  def test_every_group_has_its_pinned_number_of_cases
    counts = {
      'identityToken.normalization' => vectors['identityToken']['normalization'].length,
      'identityToken.sign' => vectors['identityToken']['sign'].length,
      'webhookSignature.sign' => vectors['webhookSignature']['sign'].length,
      'webhookSignature.verify' => vectors['webhookSignature']['verify'].length,
      'idempotencyKey.cases' => vectors['idempotencyKey']['cases'].length
    }
    assert_equal({ 'identityToken.normalization' => 32, 'identityToken.sign' => 4, 'webhookSignature.sign' => 3,
                   'webhookSignature.verify' => 56, 'idempotencyKey.cases' => 19 }, counts)
  end

  def test_protocol_constants_match_the_vectors
    assert_equal vectors['webhookSignature']['header'], ConsentIQ::SIGNATURE_HEADER.downcase
    assert_equal vectors['webhookSignature']['toleranceSeconds'], ConsentIQ::SIGNATURE_TOLERANCE_SECONDS
    assert_equal vectors['identityToken']['maxTtlSeconds'], ConsentIQ::IDENTITY_TOKEN_MAX_TTL_SECONDS
    assert_equal vectors['idempotencyKey']['header'], ConsentIQ::IDEMPOTENCY_HEADER
    assert_equal vectors['idempotencyKey']['pattern'], ConsentIQ::Generated::Protocol::IDEMPOTENCY_KEY_PATTERN_ECMA
  end

  def test_identifier_normalization
    cases = vectors['identityToken']['normalization']
    refute_empty cases
    cases.each do |c|
      outcome = begin
        ConsentIQ.normalize_identifier(c['input'])
      rescue ArgumentError
        :refused
      end
      if c['expected'].nil?
        assert_equal :refused, outcome, "#{c['id']}: must refuse"
      elsif c['sdkMayRefuse']
        assert_includes [c['expected'], :refused], outcome, c['id']
      else
        assert_equal c['expected'], outcome, c['id']
      end
    end
  end

  def test_identity_token_signing
    cases = vectors['identityToken']['sign']
    refute_empty cases
    cases.each do |c|
      token = ConsentIQ.sign_identity_token(identifier: c['identifier'], consent_point_token: c['consentPointToken'],
                                            secret: c['secret'], ttl_seconds: c['ttlSeconds'], now: c['now'])
      assert_equal c['expected'], token, c['id']
    end
  end

  def test_webhook_signing
    cases = vectors['webhookSignature']['sign']
    refute_empty cases
    cases.each do |c|
      assert_equal c['expected'], ConsentIQ.sign_webhook_payload(c['body'], c['secret'], timestamp: c['timestamp']),
                   c['id']
    end
  end

  def test_webhook_verification
    tolerance = vectors['webhookSignature']['toleranceSeconds']
    cases = vectors['webhookSignature']['verify']
    refute_empty cases
    cases.each do |c|
      outcome = begin
        ConsentIQ.verify_webhook(c['body'], c['headers'], c['secret'], tolerance_seconds: tolerance, now: c['now'])
        'ok'
      rescue ConsentIQ::WebhookVerificationError => e
        e.reason
      end
      assert_equal c['expected'], outcome, c['id']
    end
  end

  def test_every_verification_reason_is_a_generated_failure
    expected = vectors['webhookSignature']['verify'].map { |c| c['expected'] }.uniq - ['ok']
    assert_equal ConsentIQ::WebhookVerificationFailure::ALL.sort, expected.sort
  end

  def test_idempotency_keys
    cases = vectors['idempotencyKey']['cases']
    refute_empty cases
    cases.each do |c|
      assert_equal c['valid'], ConsentIQ.valid_idempotency_key?(c['key']), c['key'].inspect
    end
  end

  def test_record_refuses_an_invalid_key_before_sending
    transport = FakeTransport.new(RuntimeError.new('must not be called'))
    client = ConsentIQ::Client.new(base_url: 'https://consent.example.com', api_key: 'iqk_test', transport: transport)
    vectors['idempotencyKey']['cases'].reject { |c| c['valid'] }.each do |c|
      assert_raises(ArgumentError, c['key'].inspect) do
        client.consents.record(token: 't', email: 'a@b.co', items: { 'i1' => true }, idempotency_key: c['key'])
      end
    end
    assert_empty transport.calls
  end
end
