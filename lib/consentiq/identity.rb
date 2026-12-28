# frozen_string_literal: true

require 'openssl'

module ConsentIQ
  # @api private
  module Identity
    DEFAULT_TTL_SECONDS = Generated::Protocol::IDENTITY_TOKEN_DEFAULT_TTL_SECONDS
    # ECMAScript's WhiteSpace and LineTerminator set, which String.prototype.trim and \s use. Unicode's
    # White_Space differs: it adds NEL (U+0085) and leaves out the BOM (U+FEFF).
    JS_SPACE = "\t\n\v\f\r \u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000\uFEFF"
    PHONE_SEPARATORS = /[#{JS_SPACE}().-]/
    # Eight digits at least, so a number too short to be valid is refused as the server refuses it. Niue
    # (+683) and Tokelau (+690) have valid seven-digit numbers, which this refuses too: send those with
    # identity_token.
    E164 = /\A\+[1-9]\d{7,14}\z/
    EMAIL = /\A[^#{JS_SPACE}@]+@[^#{JS_SPACE}@]+\.[^#{JS_SPACE}@]+\z/
    EMAIL_MAX_LENGTH = 254
    NOT_SPACE = /[^#{JS_SPACE}]/
    CAPITAL_SIGMA = "\u03A3"
    FINAL_SIGMA = "\u03C2"

    module_function

    # String.prototype.trim. It looks for the first and last character that is not a space instead of
    # matching /[space]+\z/, which takes quadratic time on a long run of spaces in the middle of a string
    # on Ruby 3.1 (60,000 tabs took 25 seconds). The webhook signature header goes through this before
    # it is verified.
    def trim(text)
      first = text.index(NOT_SPACE)
      first ? text[first..text.rindex(NOT_SPACE)] : text[0, 0]
    end

    def normalize(identifier)
      trimmed = trim(utf8(identifier))
      if trimmed.include?('@')
        # JavaScript counts UTF-16 code units, so a character outside the BMP counts twice. The length
        # check comes first: it caps the backtracking EMAIL can do on a domain with many dots.
        if trimmed.encode(Encoding::UTF_16LE).bytesize / 2 > EMAIL_MAX_LENGTH || !EMAIL.match?(trimmed)
          raise ArgumentError, 'An email must be a single address such as person@example.com'
        end

        return lowercase(trimmed)
      end
      phone = trimmed.gsub(PHONE_SEPARATORS, '')
      unless E164.match?(phone)
        raise ArgumentError, 'A phone number must be in E.164 form with its country code, for example +919876543210'
      end

      phone
    end

    def utf8(identifier)
      raise ArgumentError, 'identifier must be a String' unless identifier.is_a?(String)

      text = if identifier.encoding == Encoding::BINARY
               identifier.dup.force_encoding(Encoding::UTF_8)
             else
               identifier.encode(Encoding::UTF_8)
             end
      raise ArgumentError, 'identifier is not valid UTF-8' unless text.valid_encoding?

      text
    rescue EncodingError
      raise ArgumentError, 'identifier cannot be read as UTF-8'
    end

    # String#downcase maps every capital sigma to σ; JavaScript's toLowerCase applies Unicode's
    # Final_Sigma rule and writes ς at the end of a word.
    def lowercase(text)
      chars = text.chars
      chars.each_with_index.map do |char, index|
        char == CAPITAL_SIGMA && final_sigma?(chars, index) ? FINAL_SIGMA : char.downcase
      end.join
    end

    def final_sigma?(chars, index)
      before = chars[0...index].reverse.find { |c| !c.match?(/\p{Case_Ignorable}/) }
      after = chars[(index + 1)..].find { |c| !c.match?(/\p{Case_Ignorable}/) }
      !before.nil? && before.match?(/\p{Cased}/) && (after.nil? || !after.match?(/\p{Cased}/))
    end

    def sign(identifier:, consent_point_token:, secret:, ttl_seconds: DEFAULT_TTL_SECONDS, now: nil)
      Signature.require_secret(secret)
      unless ttl_seconds.is_a?(Integer) && ttl_seconds.between?(IDENTITY_TOKEN_MIN_TTL_SECONDS,
                                                                IDENTITY_TOKEN_MAX_TTL_SECONDS)
        raise ArgumentError, "ttl_seconds must be a whole number from #{IDENTITY_TOKEN_MIN_TTL_SECONDS} " \
                             "to #{IDENTITY_TOKEN_MAX_TTL_SECONDS}"
      end

      exp = (now || Time.now.to_i) + ttl_seconds
      message = "#{normalize(identifier)}:#{consent_point_token}:#{exp}"
      "#{Generated::Protocol::IDENTITY_TOKEN_VERSION}.#{exp}.#{OpenSSL::HMAC.hexdigest('SHA512', secret, message)}"
    end
  end
end
