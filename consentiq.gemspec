# frozen_string_literal: true

require_relative 'lib/consentiq/version'

Gem::Specification.new do |spec|
  spec.name = 'consentiq'
  spec.version = ConsentIQ::VERSION
  spec.authors = ['IQWorks']
  spec.summary = 'ConsentIQ server SDK for Ruby'
  spec.description = 'Record and check consent for DPDP, GDPR and PDPL from Ruby backends, send events ' \
                     'from your own systems, and verify the webhooks ConsentIQ sends.'
  spec.homepage = 'https://github.com/iqworksai/consentiq-ruby'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.1'

  spec.metadata = {
    'homepage_uri' => spec.homepage,
    'source_code_uri' => spec.homepage,
    'bug_tracker_uri' => "#{spec.homepage}/issues",
    'documentation_uri' => "#{spec.homepage}#readme",
    'keywords' => 'consent, dpdp, gdpr, pdpl',
    'rubygems_mfa_required' => 'true'
  }

  spec.files = Dir['lib/**/*.rb'] + %w[LICENSE README.md]
  spec.require_paths = ['lib']
end
