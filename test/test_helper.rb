# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)
require 'consentiq'
require 'json'
require 'pp'
require 'yaml'
require 'minitest/autorun'

class FakeTransport
  attr_reader :calls

  # Each step is a ConsentIQ::Response, an exception to raise, or a Proc returning either.
  def initialize(*steps)
    @steps = steps
    @calls = []
  end

  def call(**request)
    @calls << request
    step = @steps.length > 1 ? @steps.shift : @steps.first
    step = step.call(request) if step.is_a?(Proc)
    raise step if step.is_a?(Exception)

    step
  end

  def body(index = 0)
    raw = @calls.fetch(index)[:body]
    raw && JSON.parse(raw)
  end

  def headers(index = 0)
    @calls.fetch(index)[:headers]
  end
end

module ResponseHelpers
  ITEM = { 'consent_item_id' => 'i1', 'label' => 'Marketing', 'description' => 'Offers', 'is_required' => false,
           'data_items' => [] }.freeze

  CONSENT_POINT = {
    'token' => 't', 'branding' => {}, 'consentItems' => [ITEM], 'consentVariant' => 'adult',
    'content' => { 'consentItems' => [ITEM], 'dpo' => {}, 'intro' => '', 'personalData' => '', 'purposeText' => '',
                   'rights' => '', 'statement' => '', 'subtitle' => '' },
    'defaultLanguage' => 'en', 'dir' => 'ltr', 'identifierType' => 'email', 'isRtl' => false, 'lang' => 'en',
    'languages' => [{ 'code' => 'en', 'isRtl' => false }], 'mode' => 'api', 'recordRefusals' => false,
    'requireCaptcha' => false, 'skipIfGranted' => false
  }.freeze

  CAPTURED = {
    'consentMethod' => 'api', 'consentPageId' => 'cp1', 'consentedAt' => '2026-01-01T00:00:00Z', 'geoCountry' => nil,
    'decisions' => { 'purposes' => [{ 'consentItemId' => 'i1', 'isRequired' => false, 'label' => 'Marketing',
                                      'status' => 'granted' }] },
    'privacyNotice' => { 'id' => 'n1', 'version' => 1 }, 'propertyKey' => 'pk', 'regulationApplied' => 'dpdp'
  }.freeze

  def ok(body = {}, headers = {})
    ConsentIQ::Response.new(status: 200, headers: headers, body: JSON.generate({ 'success' => true }.merge(body)))
  end

  def answer(status, body, headers = {})
    ConsentIQ::Response.new(status: status, headers: headers, body: body.is_a?(String) ? body : JSON.generate(body))
  end
end
