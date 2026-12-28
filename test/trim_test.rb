# frozen_string_literal: true

require_relative 'test_helper'

class TrimTest < Minitest::Test
  SECRET = 'whsec_test'
  NOW = 1_800_000_000
  # A long run of spaces between two other characters: the input that made the old /[space]+\z/ trim
  # take quadratic time on Ruby 3.1.
  SPACES = "a#{"\t" * 100_000}x".freeze

  def trim(text)
    ConsentIQ::Identity.trim(text)
  end

  # Seconds the block took. Benchmark is not a default gem from Ruby 4.0.
  def seconds
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    yield
    Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
  end

  def test_trims_what_javascript_trims
    edges = "\t\n\v\f\r \u00A0\u1680\u2000\u2005\u200A\u2028\u2029\u202F\u205F\u3000\uFEFF"
    assert_equal "a \t b", trim("#{edges}a \t b#{edges}")
  end

  def test_keeps_what_javascript_keeps
    assert_equal "\u0085a\u200B", trim(" \u0085a\u200B ")
  end

  def test_a_string_of_spaces_or_nothing_trims_to_empty
    assert_equal '', trim(" \t\u3000")
    assert_equal '', trim('')
    refute_predicate trim(' '), :frozen?
  end

  def test_keeps_the_encoding
    assert_equal Encoding::UTF_8, trim(' a ').encoding
    assert_equal Encoding::UTF_8, trim(' ').encoding
  end

  def test_a_long_run_of_spaces_in_an_identifier_is_quick
    took = seconds do
      assert_raises(ArgumentError) { ConsentIQ.normalize_identifier(SPACES) }
    end
    assert_operator took, :<, 1, 'normalize_identifier took too long on a long run of spaces'
  end

  def test_a_long_run_of_spaces_in_the_signature_header_is_quick
    took = seconds do
      error = assert_raises(ConsentIQ::WebhookVerificationError) do
        ConsentIQ.verify_webhook('{}', { 'x-iqworks-signature' => "t=#{NOW},v1=#{SPACES}" }, SECRET, now: NOW)
      end
      assert_equal ConsentIQ::WebhookVerificationFailure::MALFORMED_SIGNATURE, error.reason
    end
    assert_operator took, :<, 1, 'verify_webhook took too long on a long run of spaces'
  end
end
