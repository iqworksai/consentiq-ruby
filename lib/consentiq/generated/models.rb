# Code generated from the ConsentIQ OpenAPI spec. DO NOT EDIT.
# frozen_string_literal: true

module ConsentIQ
  module Generated
    # What was recorded. Sent with a new save; an answer replayed for an Idempotency-Key leaves it out.
    class CapturedConsent
      attr_reader :consent_method
      attr_reader :consent_page_id
      attr_reader :consented_at
      attr_reader :decisions
      attr_reader :geo_country
      attr_reader :privacy_notice
      attr_reader :property_key
      attr_reader :regulation_applied

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['consentMethod', 'consentPageId', 'consentedAt', 'decisions', 'geoCountry', 'privacyNotice', 'propertyKey', 'regulationApplied'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['consentMethod', 'consentPageId', 'consentedAt', 'decisions', 'privacyNotice', 'propertyKey', 'regulationApplied'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'consentMethod' => :consent_method, 'consentPageId' => :consent_page_id, 'consentedAt' => :consented_at, 'decisions' => :decisions, 'geoCountry' => :geo_country, 'privacyNotice' => :privacy_notice, 'propertyKey' => :property_key, 'regulationApplied' => :regulation_applied }.freeze

      def initialize(consent_method: nil, consent_page_id: nil, consented_at: nil, decisions: nil, geo_country: nil, privacy_notice: nil, property_key: nil, regulation_applied: nil)
        @consent_method = consent_method
        @consent_page_id = consent_page_id
        @consented_at = consented_at
        @decisions = decisions
        @geo_country = geo_country
        @privacy_notice = privacy_notice
        @property_key = property_key
        @regulation_applied = regulation_applied
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          consent_method: hash['consentMethod'],
          consent_page_id: hash['consentPageId'],
          consented_at: hash['consentedAt'],
          decisions: CapturedConsentDecisions.from_h(hash['decisions']),
          geo_country: hash['geoCountry'],
          privacy_notice: CapturedConsentPrivacyNotice.from_h(hash['privacyNotice']),
          property_key: hash['propertyKey'],
          regulation_applied: hash['regulationApplied'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'consentMethod' => @consent_method,
          'consentPageId' => @consent_page_id,
          'consentedAt' => @consented_at,
          'decisions' => @decisions&.to_h,
          'geoCountry' => @geo_country,
          'privacyNotice' => @privacy_notice&.to_h,
          'propertyKey' => @property_key,
          'regulationApplied' => @regulation_applied,
        }.merge({
        }.compact)
      end
    end

    class CapturedConsentDecisions
      attr_reader :purposes

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['purposes'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['purposes'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'purposes' => :purposes }.freeze

      def initialize(purposes: nil)
        @purposes = purposes
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          purposes: hash['purposes']&.map { |v0| CapturedPurposeDecision.from_h(v0) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'purposes' => @purposes&.map { |v0| v0&.to_h },
        }.merge({
        }.compact)
      end
    end

    class CapturedConsentPrivacyNotice
      attr_reader :id
      attr_reader :version

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['id', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['id'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'id' => :id, 'version' => :version }.freeze

      def initialize(id: nil, version: nil)
        @id = id
        @version = version
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          id: hash['id'],
          version: hash['version'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'id' => @id,
          'version' => @version,
        }.merge({
        }.compact)
      end
    end

    class CapturedPurposeDecision
      attr_reader :consent_item_id
      attr_reader :is_required
      attr_reader :label
      attr_reader :status

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['consentItemId', 'isRequired', 'label', 'status'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['consentItemId', 'isRequired', 'status'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'consentItemId' => :consent_item_id, 'isRequired' => :is_required, 'label' => :label, 'status' => :status }.freeze

      def initialize(consent_item_id: nil, is_required: nil, label: nil, status: nil)
        @consent_item_id = consent_item_id
        @is_required = is_required
        @label = label
        @status = status
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          consent_item_id: hash['consentItemId'],
          is_required: hash['isRequired'],
          label: hash['label'],
          status: hash['status'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'consentItemId' => @consent_item_id,
          'isRequired' => @is_required,
          'label' => @label,
          'status' => @status,
        }.merge({
        }.compact)
      end
    end

    class CollectRequest
      # Where the person agreed. Shown on the record. Requires an API key.
      attr_reader :channel
      # Consent item ID to granted (true) or declined (false). Required unless refusal is true.
      attr_reader :consent_item_consents
      # Required when the consent page identifies people by email.
      attr_reader :email
      # Call ID, recording reference or conversation ID that proves the person agreed. Requires an API key.
      attr_reader :evidence_ref
      # A v2 identity token for this person and consent page, signed with the property's identity secret: v2.<expiry unix seconds>.<hex HMAC-SHA512 of "<identifier>:<consent point token>:<expiry>">, expiring 1 to 3600 seconds from now. The record then shows the identity as verified by your organization. Required when the property requires a verified identity; a token that does not verify is refused, never ignored.
      attr_reader :identity_token
      # Language code the notice was presented in.
      attr_reader :lang
      # Server calls use api.
      attr_reader :mode
      # Caller number in E.164 form, for example +919876543210. Send phone or email, whichever the consent page identifies people by.
      attr_reader :phone
      # Two-letter country code, for example IN, for a phone number sent without its country code. Without it, your organization's country is used.
      attr_reader :phone_country
      # Record an all-declined decision.
      attr_reader :refusal
      # The consent point token of the consent page.
      attr_reader :token

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['mode', 'token'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['mode', 'token'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'channel' => :channel, 'consentItemConsents' => :consent_item_consents, 'email' => :email, 'evidenceRef' => :evidence_ref, 'identityToken' => :identity_token, 'lang' => :lang, 'mode' => :mode, 'phone' => :phone, 'phoneCountry' => :phone_country, 'refusal' => :refusal, 'token' => :token }.freeze

      def initialize(channel: nil, consent_item_consents: nil, email: nil, evidence_ref: nil, identity_token: nil, lang: nil, mode: nil, phone: nil, phone_country: nil, refusal: nil, token: nil)
        @channel = channel
        @consent_item_consents = consent_item_consents
        @email = email
        @evidence_ref = evidence_ref
        @identity_token = identity_token
        @lang = lang
        @mode = mode
        @phone = phone
        @phone_country = phone_country
        @refusal = refusal
        @token = token
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          channel: hash['channel'],
          consent_item_consents: hash['consentItemConsents'],
          email: hash['email'],
          evidence_ref: hash['evidenceRef'],
          identity_token: hash['identityToken'],
          lang: hash['lang'],
          mode: hash['mode'],
          phone: hash['phone'],
          phone_country: hash['phoneCountry'],
          refusal: hash['refusal'],
          token: hash['token'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'mode' => @mode,
          'token' => @token,
        }.merge({
          'channel' => @channel,
          'consentItemConsents' => @consent_item_consents,
          'email' => @email,
          'evidenceRef' => @evidence_ref,
          'identityToken' => @identity_token,
          'lang' => @lang,
          'phone' => @phone,
          'phoneCountry' => @phone_country,
          'refusal' => @refusal,
        }.compact)
      end
    end

    class CollectResponse
      attr_reader :consent
      attr_reader :consent_id
      attr_reader :proof_hash
      # Sent only for the hosted redirect and popup modes, so never in answer to mode api.
      attr_reader :redirect_url
      attr_reader :success

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['consentId', 'proofHash', 'success'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['consentId', 'proofHash', 'success'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'consent' => :consent, 'consentId' => :consent_id, 'proofHash' => :proof_hash, 'redirectUrl' => :redirect_url, 'success' => :success }.freeze

      def initialize(consent: nil, consent_id: nil, proof_hash: nil, redirect_url: nil, success: nil)
        @consent = consent
        @consent_id = consent_id
        @proof_hash = proof_hash
        @redirect_url = redirect_url
        @success = success
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          consent: CapturedConsent.from_h(hash['consent']),
          consent_id: hash['consentId'],
          proof_hash: hash['proofHash'],
          redirect_url: hash['redirectUrl'],
          success: hash['success'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'consentId' => @consent_id,
          'proofHash' => @proof_hash,
          'success' => @success,
        }.merge({
          'consent' => @consent&.to_h,
          'redirectUrl' => @redirect_url,
        }.compact)
      end
    end

    # The consent.created webhook.
    class ConsentCreatedEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: ConsentWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # Fields not named here are also sent; a client must ignore what it does not know.
    class ConsentPoint
      attr_reader :branding
      attr_reader :children_statement_by_lang
      # The same as content.consentItems.
      attr_reader :consent_items
      attr_reader :consent_variant
      attr_reader :content
      # The caller's country, when it could be worked out.
      attr_reader :default_country
      attr_reader :default_language
      attr_reader :dir
      attr_reader :disabled_statement_by_lang
      attr_reader :fiduciary_label
      attr_reader :guardian_verification_strict
      # Which identifier collect needs for this page.
      attr_reader :identifier_type
      attr_reader :identity_verification_enabled
      attr_reader :is_rtl
      attr_reader :kiosk
      # The language this answer is in.
      attr_reader :lang
      attr_reader :languages
      attr_reader :min_kiosk_version
      attr_reader :mode
      attr_reader :notice_by_lang
      attr_reader :notice_url
      attr_reader :preference_center_url
      # Deprecated: kept for older clients. Older name for consentItems, with purpose_id for consent_item_id. Use consentItems.
      attr_reader :purposes
      attr_reader :read_aloud
      # Whether collect accepts refusal: true.
      attr_reader :record_refusals
      attr_reader :regulation_label
      attr_reader :require_captcha
      # Whether consent-status answers a caller without an identity token.
      attr_reader :skip_if_granted
      attr_reader :statement_by_lang
      attr_reader :success
      attr_reader :token
      attr_reader :turnstile_site_key
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['branding', 'childrenStatementByLang', 'consentItems', 'consentVariant', 'content', 'defaultCountry', 'defaultLanguage', 'dir', 'disabledStatementByLang', 'fiduciaryLabel', 'guardianVerificationStrict', 'identifierType', 'identityVerificationEnabled', 'isRtl', 'kiosk', 'lang', 'languages', 'minKioskVersion', 'mode', 'noticeByLang', 'noticeUrl', 'preferenceCenterUrl', 'purposes', 'readAloud', 'recordRefusals', 'regulationLabel', 'requireCaptcha', 'skipIfGranted', 'statementByLang', 'success', 'token', 'turnstileSiteKey'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['branding', 'consentItems', 'consentVariant', 'content', 'defaultLanguage', 'dir', 'identifierType', 'isRtl', 'lang', 'languages', 'mode', 'recordRefusals', 'requireCaptcha', 'skipIfGranted', 'success', 'token'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['branding', 'consentItems', 'consentVariant', 'content', 'defaultLanguage', 'dir', 'identifierType', 'isRtl', 'lang', 'languages', 'mode', 'recordRefusals', 'requireCaptcha', 'skipIfGranted', 'success', 'token'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'branding' => :branding, 'childrenStatementByLang' => :children_statement_by_lang, 'consentItems' => :consent_items, 'consentVariant' => :consent_variant, 'content' => :content, 'defaultCountry' => :default_country, 'defaultLanguage' => :default_language, 'dir' => :dir, 'disabledStatementByLang' => :disabled_statement_by_lang, 'fiduciaryLabel' => :fiduciary_label, 'guardianVerificationStrict' => :guardian_verification_strict, 'identifierType' => :identifier_type, 'identityVerificationEnabled' => :identity_verification_enabled, 'isRtl' => :is_rtl, 'kiosk' => :kiosk, 'lang' => :lang, 'languages' => :languages, 'minKioskVersion' => :min_kiosk_version, 'mode' => :mode, 'noticeByLang' => :notice_by_lang, 'noticeUrl' => :notice_url, 'preferenceCenterUrl' => :preference_center_url, 'purposes' => :purposes, 'readAloud' => :read_aloud, 'recordRefusals' => :record_refusals, 'regulationLabel' => :regulation_label, 'requireCaptcha' => :require_captcha, 'skipIfGranted' => :skip_if_granted, 'statementByLang' => :statement_by_lang, 'success' => :success, 'token' => :token, 'turnstileSiteKey' => :turnstile_site_key }.freeze

      def initialize(branding: nil, children_statement_by_lang: nil, consent_items: nil, consent_variant: nil, content: nil, default_country: nil, default_language: nil, dir: nil, disabled_statement_by_lang: nil, fiduciary_label: nil, guardian_verification_strict: nil, identifier_type: nil, identity_verification_enabled: nil, is_rtl: nil, kiosk: nil, lang: nil, languages: nil, min_kiosk_version: nil, mode: nil, notice_by_lang: nil, notice_url: nil, preference_center_url: nil, purposes: nil, read_aloud: nil, record_refusals: nil, regulation_label: nil, require_captcha: nil, skip_if_granted: nil, statement_by_lang: nil, success: nil, token: nil, turnstile_site_key: nil, additional_properties: {})
        @branding = branding
        @children_statement_by_lang = children_statement_by_lang
        @consent_items = consent_items
        @consent_variant = consent_variant
        @content = content
        @default_country = default_country
        @default_language = default_language
        @dir = dir
        @disabled_statement_by_lang = disabled_statement_by_lang
        @fiduciary_label = fiduciary_label
        @guardian_verification_strict = guardian_verification_strict
        @identifier_type = identifier_type
        @identity_verification_enabled = identity_verification_enabled
        @is_rtl = is_rtl
        @kiosk = kiosk
        @lang = lang
        @languages = languages
        @min_kiosk_version = min_kiosk_version
        @mode = mode
        @notice_by_lang = notice_by_lang
        @notice_url = notice_url
        @preference_center_url = preference_center_url
        @purposes = purposes
        @read_aloud = read_aloud
        @record_refusals = record_refusals
        @regulation_label = regulation_label
        @require_captcha = require_captcha
        @skip_if_granted = skip_if_granted
        @statement_by_lang = statement_by_lang
        @success = success
        @token = token
        @turnstile_site_key = turnstile_site_key
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          branding: ConsentPointBranding.from_h(hash['branding']),
          children_statement_by_lang: hash['childrenStatementByLang'],
          consent_items: hash['consentItems']&.map { |v0| ConsentPointItem.from_h(v0) },
          consent_variant: hash['consentVariant'],
          content: ConsentPointContent.from_h(hash['content']),
          default_country: hash['defaultCountry'],
          default_language: hash['defaultLanguage'],
          dir: hash['dir'],
          disabled_statement_by_lang: hash['disabledStatementByLang'],
          fiduciary_label: hash['fiduciaryLabel'],
          guardian_verification_strict: hash['guardianVerificationStrict'],
          identifier_type: hash['identifierType'],
          identity_verification_enabled: hash['identityVerificationEnabled'],
          is_rtl: hash['isRtl'],
          kiosk: hash['kiosk'],
          lang: hash['lang'],
          languages: hash['languages']&.map { |v0| ConsentPointLanguage.from_h(v0) },
          min_kiosk_version: hash['minKioskVersion'],
          mode: hash['mode'],
          notice_by_lang: hash['noticeByLang'],
          notice_url: hash['noticeUrl'],
          preference_center_url: hash['preferenceCenterUrl'],
          purposes: hash['purposes'],
          read_aloud: hash['readAloud'],
          record_refusals: hash['recordRefusals'],
          regulation_label: hash['regulationLabel'],
          require_captcha: hash['requireCaptcha'],
          skip_if_granted: hash['skipIfGranted'],
          statement_by_lang: hash['statementByLang'],
          success: hash['success'],
          token: hash['token'],
          turnstile_site_key: hash['turnstileSiteKey'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'branding' => @branding&.to_h,
          'consentItems' => @consent_items&.map { |v0| v0&.to_h },
          'consentVariant' => @consent_variant,
          'content' => @content&.to_h,
          'defaultLanguage' => @default_language,
          'dir' => @dir,
          'identifierType' => @identifier_type,
          'isRtl' => @is_rtl,
          'lang' => @lang,
          'languages' => @languages&.map { |v0| v0&.to_h },
          'mode' => @mode,
          'recordRefusals' => @record_refusals,
          'requireCaptcha' => @require_captcha,
          'skipIfGranted' => @skip_if_granted,
          'success' => @success,
          'token' => @token,
        }.merge({
          'childrenStatementByLang' => @children_statement_by_lang,
          'defaultCountry' => @default_country,
          'disabledStatementByLang' => @disabled_statement_by_lang,
          'fiduciaryLabel' => @fiduciary_label,
          'guardianVerificationStrict' => @guardian_verification_strict,
          'identityVerificationEnabled' => @identity_verification_enabled,
          'kiosk' => @kiosk,
          'minKioskVersion' => @min_kiosk_version,
          'noticeByLang' => @notice_by_lang,
          'noticeUrl' => @notice_url,
          'preferenceCenterUrl' => @preference_center_url,
          'purposes' => @purposes,
          'readAloud' => @read_aloud,
          'regulationLabel' => @regulation_label,
          'statementByLang' => @statement_by_lang,
          'turnstileSiteKey' => @turnstile_site_key,
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentPointBranding
      attr_reader :company_name
      attr_reader :logo_url
      attr_reader :presentation
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['companyName', 'logoUrl', 'presentation'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = [].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = [].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'companyName' => :company_name, 'logoUrl' => :logo_url, 'presentation' => :presentation }.freeze

      def initialize(company_name: nil, logo_url: nil, presentation: nil, additional_properties: {})
        @company_name = company_name
        @logo_url = logo_url
        @presentation = presentation
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          company_name: hash['companyName'],
          logo_url: hash['logoUrl'],
          presentation: hash['presentation'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
        }.merge({
          'companyName' => @company_name,
          'logoUrl' => @logo_url,
          'presentation' => @presentation,
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentPointContent
      attr_reader :children_statement
      attr_reader :consent_items
      attr_reader :contact
      attr_reader :custom_tags
      attr_reader :dpo
      attr_reader :intro
      attr_reader :personal_data
      attr_reader :purpose_text
      attr_reader :retention_text
      attr_reader :rights
      attr_reader :statement
      attr_reader :subtitle
      attr_reader :ui
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['childrenStatement', 'consentItems', 'contact', 'customTags', 'dpo', 'intro', 'personalData', 'purposeText', 'retentionText', 'rights', 'statement', 'subtitle', 'ui'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['consentItems', 'dpo', 'intro', 'personalData', 'purposeText', 'rights', 'statement', 'subtitle'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['consentItems', 'dpo', 'intro', 'personalData', 'purposeText', 'rights', 'subtitle'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'childrenStatement' => :children_statement, 'consentItems' => :consent_items, 'contact' => :contact, 'customTags' => :custom_tags, 'dpo' => :dpo, 'intro' => :intro, 'personalData' => :personal_data, 'purposeText' => :purpose_text, 'retentionText' => :retention_text, 'rights' => :rights, 'statement' => :statement, 'subtitle' => :subtitle, 'ui' => :ui }.freeze

      def initialize(children_statement: nil, consent_items: nil, contact: nil, custom_tags: nil, dpo: nil, intro: nil, personal_data: nil, purpose_text: nil, retention_text: nil, rights: nil, statement: nil, subtitle: nil, ui: nil, additional_properties: {})
        @children_statement = children_statement
        @consent_items = consent_items
        @contact = contact
        @custom_tags = custom_tags
        @dpo = dpo
        @intro = intro
        @personal_data = personal_data
        @purpose_text = purpose_text
        @retention_text = retention_text
        @rights = rights
        @statement = statement
        @subtitle = subtitle
        @ui = ui
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          children_statement: hash['childrenStatement'],
          consent_items: hash['consentItems']&.map { |v0| ConsentPointItem.from_h(v0) },
          contact: hash['contact'],
          custom_tags: hash['customTags'],
          dpo: ConsentPointContentDpo.from_h(hash['dpo']),
          intro: hash['intro'],
          personal_data: hash['personalData'],
          purpose_text: hash['purposeText'],
          retention_text: hash['retentionText'],
          rights: hash['rights'],
          statement: hash['statement'],
          subtitle: hash['subtitle'],
          ui: hash['ui'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'consentItems' => @consent_items&.map { |v0| v0&.to_h },
          'dpo' => @dpo&.to_h,
          'intro' => @intro,
          'personalData' => @personal_data,
          'purposeText' => @purpose_text,
          'rights' => @rights,
          'statement' => @statement,
          'subtitle' => @subtitle,
        }.merge({
          'childrenStatement' => @children_statement,
          'contact' => @contact,
          'customTags' => @custom_tags,
          'retentionText' => @retention_text,
          'ui' => @ui,
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentPointContentDpo
      attr_reader :email
      attr_reader :name
      attr_reader :phone

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = [].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = [].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'email' => :email, 'name' => :name, 'phone' => :phone }.freeze

      def initialize(email: nil, name: nil, phone: nil)
        @email = email
        @name = name
        @phone = phone
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          email: hash['email'],
          name: hash['name'],
          phone: hash['phone'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
        }.merge({
          'email' => @email,
          'name' => @name,
          'phone' => @phone,
        }.compact)
      end
    end

    class ConsentPointItem
      # The key to use in consentItemConsents.
      attr_reader :consent_item_id
      attr_reader :data_items
      attr_reader :description
      # True when the consent cannot be recorded without this item granted. A marketing item is never required.
      attr_reader :is_required
      attr_reader :label

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['consent_item_id', 'data_items', 'description', 'is_required', 'label'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['consent_item_id', 'description', 'is_required', 'label'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'consent_item_id' => :consent_item_id, 'data_items' => :data_items, 'description' => :description, 'is_required' => :is_required, 'label' => :label }.freeze

      def initialize(consent_item_id: nil, data_items: nil, description: nil, is_required: nil, label: nil)
        @consent_item_id = consent_item_id
        @data_items = data_items
        @description = description
        @is_required = is_required
        @label = label
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          consent_item_id: hash['consent_item_id'],
          data_items: hash['data_items'],
          description: hash['description'],
          is_required: hash['is_required'],
          label: hash['label'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'consent_item_id' => @consent_item_id,
          'data_items' => @data_items,
          'description' => @description,
          'is_required' => @is_required,
          'label' => @label,
        }.merge({
        }.compact)
      end
    end

    class ConsentPointLanguage
      attr_reader :code
      attr_reader :is_rtl
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['code', 'isRtl'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['code', 'isRtl'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['code', 'isRtl'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'code' => :code, 'isRtl' => :is_rtl }.freeze

      def initialize(code: nil, is_rtl: nil, additional_properties: {})
        @code = code
        @is_rtl = is_rtl
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          code: hash['code'],
          is_rtl: hash['isRtl'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'code' => @code,
          'isRtl' => @is_rtl,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentStatusRequest
      # Browser callers without an identityToken, after a 428.
      attr_reader :captcha_token
      # Accepted in place of identifier on an email page.
      attr_reader :email
      # The person's email or phone number, whichever the consent page identifies people by. A server sends a phone number in E.164 form.
      attr_reader :identifier
      # A v2 identity token for this identifier and consent point. Required from a server.
      attr_reader :identity_token
      # Accepted in place of identifier on a phone page.
      attr_reader :phone
      # Two-letter country code for a phone number sent without its country code.
      attr_reader :phone_country
      # Which of the consent page's redirects to return as redirectUrl. Used only when the identity token verifies.
      attr_reader :redirect
      # The consent point token of the consent page.
      attr_reader :token

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['token'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['token'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'captchaToken' => :captcha_token, 'email' => :email, 'identifier' => :identifier, 'identityToken' => :identity_token, 'phone' => :phone, 'phoneCountry' => :phone_country, 'redirect' => :redirect, 'token' => :token }.freeze

      def initialize(captcha_token: nil, email: nil, identifier: nil, identity_token: nil, phone: nil, phone_country: nil, redirect: nil, token: nil)
        @captcha_token = captcha_token
        @email = email
        @identifier = identifier
        @identity_token = identity_token
        @phone = phone
        @phone_country = phone_country
        @redirect = redirect
        @token = token
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          captcha_token: hash['captchaToken'],
          email: hash['email'],
          identifier: hash['identifier'],
          identity_token: hash['identityToken'],
          phone: hash['phone'],
          phone_country: hash['phoneCountry'],
          redirect: hash['redirect'],
          token: hash['token'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'token' => @token,
        }.merge({
          'captchaToken' => @captcha_token,
          'email' => @email,
          'identifier' => @identifier,
          'identityToken' => @identity_token,
          'phone' => @phone,
          'phoneCountry' => @phone_country,
          'redirect' => @redirect,
        }.compact)
      end
    end

    class ConsentStatusResponse
      # Only when skip is true and the identity token verified.
      attr_reader :consent_id
      # Only when skip is true and the identity token verified.
      attr_reader :redirect_url
      # True when the person already holds a current consent with every required item granted.
      attr_reader :skip
      attr_reader :success

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['skip', 'success'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['skip', 'success'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'consentId' => :consent_id, 'redirectUrl' => :redirect_url, 'skip' => :skip, 'success' => :success }.freeze

      def initialize(consent_id: nil, redirect_url: nil, skip: nil, success: nil)
        @consent_id = consent_id
        @redirect_url = redirect_url
        @skip = skip
        @success = success
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          consent_id: hash['consentId'],
          redirect_url: hash['redirectUrl'],
          skip: hash['skip'],
          success: hash['success'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'skip' => @skip,
          'success' => @success,
        }.merge({
          'consentId' => @consent_id,
          'redirectUrl' => @redirect_url,
        }.compact)
      end
    end

    # The consent.updated webhook.
    class ConsentUpdatedEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: ConsentWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentWebhookChanges
      # Category codes whose decision changed.
      attr_reader :categories
      # Channel codes whose decision changed.
      attr_reader :channels
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['categories', 'channels'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['categories', 'channels'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['categories', 'channels'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'categories' => :categories, 'channels' => :channels }.freeze

      def initialize(categories: nil, channels: nil, additional_properties: {})
        @categories = categories
        @channels = channels
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          categories: hash['categories'],
          channels: hash['channels'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'categories' => @categories,
          'channels' => @channels,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentWebhookCodeDecision
      attr_reader :code
      attr_reader :status
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['code', 'status'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['code', 'status'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['code', 'status'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'code' => :code, 'status' => :status }.freeze

      def initialize(code: nil, status: nil, additional_properties: {})
        @code = code
        @status = status
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          code: hash['code'],
          status: hash['status'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'code' => @code,
          'status' => @status,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # The data of a consent.* webhook. Data-blind: identifiers arrive only as hashes.
    class ConsentWebhookData
      attr_reader :audit_log_id
      attr_reader :change_source
      attr_reader :changed
      attr_reader :consent_method
      attr_reader :consent_page_id
      attr_reader :consent_record_id
      attr_reader :consented_at
      # The cookie notice version the person saw.
      attr_reader :cookie_notice
      attr_reader :decisions
      attr_reader :expires_at
      attr_reader :first_consented_at
      attr_reader :geo_country
      # The privacy notice version the person saw.
      attr_reader :privacy_notice
      attr_reader :proof
      attr_reader :property_id
      # The property's public key.
      attr_reader :property_key
      attr_reader :regulation_applied
      attr_reader :subject_email_hash
      # The pseudonymous subject key.
      attr_reader :subject_id
      attr_reader :subject_phone_hash
      attr_reader :subject_type
      # The record this one replaced, on consent.updated and consent.withdrawn.
      attr_reader :supersedes_record_id
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['audit_log_id', 'change_source', 'changed', 'consent_method', 'consent_page_id', 'consent_record_id', 'consented_at', 'cookie_notice', 'decisions', 'expires_at', 'first_consented_at', 'geo_country', 'privacy_notice', 'proof', 'property_id', 'property_key', 'regulation_applied', 'subject_email_hash', 'subject_id', 'subject_phone_hash', 'subject_type', 'supersedes_record_id'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['audit_log_id', 'change_source', 'changed', 'consent_method', 'consent_page_id', 'consent_record_id', 'consented_at', 'cookie_notice', 'decisions', 'expires_at', 'first_consented_at', 'geo_country', 'privacy_notice', 'proof', 'property_id', 'property_key', 'regulation_applied', 'subject_email_hash', 'subject_id', 'subject_phone_hash', 'subject_type', 'supersedes_record_id'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['audit_log_id', 'changed', 'consent_record_id', 'consented_at', 'decisions', 'proof', 'property_id', 'property_key', 'subject_id'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'audit_log_id' => :audit_log_id, 'change_source' => :change_source, 'changed' => :changed, 'consent_method' => :consent_method, 'consent_page_id' => :consent_page_id, 'consent_record_id' => :consent_record_id, 'consented_at' => :consented_at, 'cookie_notice' => :cookie_notice, 'decisions' => :decisions, 'expires_at' => :expires_at, 'first_consented_at' => :first_consented_at, 'geo_country' => :geo_country, 'privacy_notice' => :privacy_notice, 'proof' => :proof, 'property_id' => :property_id, 'property_key' => :property_key, 'regulation_applied' => :regulation_applied, 'subject_email_hash' => :subject_email_hash, 'subject_id' => :subject_id, 'subject_phone_hash' => :subject_phone_hash, 'subject_type' => :subject_type, 'supersedes_record_id' => :supersedes_record_id }.freeze

      def initialize(audit_log_id: nil, change_source: nil, changed: nil, consent_method: nil, consent_page_id: nil, consent_record_id: nil, consented_at: nil, cookie_notice: nil, decisions: nil, expires_at: nil, first_consented_at: nil, geo_country: nil, privacy_notice: nil, proof: nil, property_id: nil, property_key: nil, regulation_applied: nil, subject_email_hash: nil, subject_id: nil, subject_phone_hash: nil, subject_type: nil, supersedes_record_id: nil, additional_properties: {})
        @audit_log_id = audit_log_id
        @change_source = change_source
        @changed = changed
        @consent_method = consent_method
        @consent_page_id = consent_page_id
        @consent_record_id = consent_record_id
        @consented_at = consented_at
        @cookie_notice = cookie_notice
        @decisions = decisions
        @expires_at = expires_at
        @first_consented_at = first_consented_at
        @geo_country = geo_country
        @privacy_notice = privacy_notice
        @proof = proof
        @property_id = property_id
        @property_key = property_key
        @regulation_applied = regulation_applied
        @subject_email_hash = subject_email_hash
        @subject_id = subject_id
        @subject_phone_hash = subject_phone_hash
        @subject_type = subject_type
        @supersedes_record_id = supersedes_record_id
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          audit_log_id: hash['audit_log_id'],
          change_source: hash['change_source'],
          changed: ConsentWebhookChanges.from_h(hash['changed']),
          consent_method: hash['consent_method'],
          consent_page_id: hash['consent_page_id'],
          consent_record_id: hash['consent_record_id'],
          consented_at: hash['consented_at'],
          cookie_notice: ConsentWebhookNotice.from_h(hash['cookie_notice']),
          decisions: ConsentWebhookDecisions.from_h(hash['decisions']),
          expires_at: hash['expires_at'],
          first_consented_at: hash['first_consented_at'],
          geo_country: hash['geo_country'],
          privacy_notice: ConsentWebhookNotice.from_h(hash['privacy_notice']),
          proof: ConsentWebhookProof.from_h(hash['proof']),
          property_id: hash['property_id'],
          property_key: hash['property_key'],
          regulation_applied: hash['regulation_applied'],
          subject_email_hash: hash['subject_email_hash'],
          subject_id: hash['subject_id'],
          subject_phone_hash: hash['subject_phone_hash'],
          subject_type: hash['subject_type'],
          supersedes_record_id: hash['supersedes_record_id'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'audit_log_id' => @audit_log_id,
          'change_source' => @change_source,
          'changed' => @changed&.to_h,
          'consent_method' => @consent_method,
          'consent_page_id' => @consent_page_id,
          'consent_record_id' => @consent_record_id,
          'consented_at' => @consented_at,
          'cookie_notice' => @cookie_notice&.to_h,
          'decisions' => @decisions&.to_h,
          'expires_at' => @expires_at,
          'first_consented_at' => @first_consented_at,
          'geo_country' => @geo_country,
          'privacy_notice' => @privacy_notice&.to_h,
          'proof' => @proof&.to_h,
          'property_id' => @property_id,
          'property_key' => @property_key,
          'regulation_applied' => @regulation_applied,
          'subject_email_hash' => @subject_email_hash,
          'subject_id' => @subject_id,
          'subject_phone_hash' => @subject_phone_hash,
          'subject_type' => @subject_type,
          'supersedes_record_id' => @supersedes_record_id,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentWebhookDecisions
      attr_reader :categories
      attr_reader :channels
      attr_reader :purposes
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['categories', 'channels', 'purposes'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['categories', 'channels', 'purposes'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['categories', 'channels', 'purposes'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'categories' => :categories, 'channels' => :channels, 'purposes' => :purposes }.freeze

      def initialize(categories: nil, channels: nil, purposes: nil, additional_properties: {})
        @categories = categories
        @channels = channels
        @purposes = purposes
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          categories: hash['categories']&.map { |v0| ConsentWebhookCodeDecision.from_h(v0) },
          channels: hash['channels']&.map { |v0| ConsentWebhookCodeDecision.from_h(v0) },
          purposes: hash['purposes']&.map { |v0| ConsentWebhookPurposeDecision.from_h(v0) },
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'categories' => @categories&.map { |v0| v0&.to_h },
          'channels' => @channels&.map { |v0| v0&.to_h },
          'purposes' => @purposes&.map { |v0| v0&.to_h },
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # Any consent.* webhook.
    class ConsentWebhookEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      # The event type. Kept a string so a receiver built today still parses an event type added later.
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: ConsentWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentWebhookNotice
      attr_reader :id
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['id', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['id', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['id'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'id' => :id, 'version' => :version }.freeze

      def initialize(id: nil, version: nil, additional_properties: {})
        @id = id
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          id: hash['id'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'id' => @id,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentWebhookProof
      attr_reader :hash_
      attr_reader :previous_hash
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['hash', 'previous_hash'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['hash', 'previous_hash'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['hash'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'hash' => :hash_, 'previous_hash' => :previous_hash }.freeze

      def initialize(hash_: nil, previous_hash: nil, additional_properties: {})
        @hash_ = hash_
        @previous_hash = previous_hash
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          hash_: hash['hash'],
          previous_hash: hash['previous_hash'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'hash' => @hash_,
          'previous_hash' => @previous_hash,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class ConsentWebhookPurposeDecision
      attr_reader :consent_item_id
      attr_reader :is_required
      attr_reader :label
      attr_reader :status
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['consent_item_id', 'is_required', 'label', 'status'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['consent_item_id', 'is_required', 'label', 'status'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['consent_item_id', 'status'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'consent_item_id' => :consent_item_id, 'is_required' => :is_required, 'label' => :label, 'status' => :status }.freeze

      def initialize(consent_item_id: nil, is_required: nil, label: nil, status: nil, additional_properties: {})
        @consent_item_id = consent_item_id
        @is_required = is_required
        @label = label
        @status = status
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          consent_item_id: hash['consent_item_id'],
          is_required: hash['is_required'],
          label: hash['label'],
          status: hash['status'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'consent_item_id' => @consent_item_id,
          'is_required' => @is_required,
          'label' => @label,
          'status' => @status,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # The consent.withdrawn webhook.
    class ConsentWithdrawnEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: ConsentWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # The dsr.assigned webhook.
    class DsrAssignedEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: DsrWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # The dsr.created webhook.
    class DsrCreatedEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: DsrWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # The dsr.overdue webhook.
    class DsrOverdueEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: DsrWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # The dsr.status_changed webhook.
    class DsrStatusChangedEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: DsrWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # The data of a dsr.* webhook. subject and details carry personal data only for an endpoint whose Admin turned it on.
    class DsrWebhookData
      attr_reader :assignee_id
      attr_reader :country
      # On dsr.overdue.
      attr_reader :days_open
      # The request details as submitted, with personal data on.
      attr_reader :details
      attr_reader :dsr_id
      # On dsr.overdue.
      attr_reader :due_days
      # On dsr.assigned.
      attr_reader :previous_assignee_id
      # On dsr.status_changed.
      attr_reader :previous_status
      attr_reader :regulation
      # The reference the person was given.
      attr_reader :request_id
      attr_reader :request_type
      attr_reader :status
      attr_reader :subject
      attr_reader :subject_email_hash
      # Not sent on dsr.overdue.
      attr_reader :subject_relationship
      # Not sent on dsr.overdue.
      attr_reader :subject_type
      attr_reader :submitted_at
      # Not sent on dsr.overdue.
      attr_reader :updated_at
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['assignee_id', 'country', 'days_open', 'details', 'dsr_id', 'due_days', 'previous_assignee_id', 'previous_status', 'regulation', 'request_id', 'request_type', 'status', 'subject', 'subject_email_hash', 'subject_relationship', 'subject_type', 'submitted_at', 'updated_at'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['assignee_id', 'country', 'dsr_id', 'regulation', 'request_id', 'request_type', 'status', 'subject', 'subject_email_hash', 'submitted_at'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['dsr_id', 'request_type'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'assignee_id' => :assignee_id, 'country' => :country, 'days_open' => :days_open, 'details' => :details, 'dsr_id' => :dsr_id, 'due_days' => :due_days, 'previous_assignee_id' => :previous_assignee_id, 'previous_status' => :previous_status, 'regulation' => :regulation, 'request_id' => :request_id, 'request_type' => :request_type, 'status' => :status, 'subject' => :subject, 'subject_email_hash' => :subject_email_hash, 'subject_relationship' => :subject_relationship, 'subject_type' => :subject_type, 'submitted_at' => :submitted_at, 'updated_at' => :updated_at }.freeze

      def initialize(assignee_id: nil, country: nil, days_open: nil, details: nil, dsr_id: nil, due_days: nil, previous_assignee_id: nil, previous_status: nil, regulation: nil, request_id: nil, request_type: nil, status: nil, subject: nil, subject_email_hash: nil, subject_relationship: nil, subject_type: nil, submitted_at: nil, updated_at: nil, additional_properties: {})
        @assignee_id = assignee_id
        @country = country
        @days_open = days_open
        @details = details
        @dsr_id = dsr_id
        @due_days = due_days
        @previous_assignee_id = previous_assignee_id
        @previous_status = previous_status
        @regulation = regulation
        @request_id = request_id
        @request_type = request_type
        @status = status
        @subject = subject
        @subject_email_hash = subject_email_hash
        @subject_relationship = subject_relationship
        @subject_type = subject_type
        @submitted_at = submitted_at
        @updated_at = updated_at
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          assignee_id: hash['assignee_id'],
          country: hash['country'],
          days_open: hash['days_open'],
          details: hash['details'],
          dsr_id: hash['dsr_id'],
          due_days: hash['due_days'],
          previous_assignee_id: hash['previous_assignee_id'],
          previous_status: hash['previous_status'],
          regulation: DsrWebhookRegulation.from_h(hash['regulation']),
          request_id: hash['request_id'],
          request_type: hash['request_type'],
          status: hash['status'],
          subject: DsrWebhookSubject.from_h(hash['subject']),
          subject_email_hash: hash['subject_email_hash'],
          subject_relationship: hash['subject_relationship'],
          subject_type: hash['subject_type'],
          submitted_at: hash['submitted_at'],
          updated_at: hash['updated_at'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'assignee_id' => @assignee_id,
          'country' => @country,
          'dsr_id' => @dsr_id,
          'regulation' => @regulation&.to_h,
          'request_id' => @request_id,
          'request_type' => @request_type,
          'status' => @status,
          'subject' => @subject&.to_h,
          'subject_email_hash' => @subject_email_hash,
          'submitted_at' => @submitted_at,
        }.merge({
          'days_open' => @days_open,
          'details' => @details,
          'due_days' => @due_days,
          'previous_assignee_id' => @previous_assignee_id,
          'previous_status' => @previous_status,
          'subject_relationship' => @subject_relationship,
          'subject_type' => @subject_type,
          'updated_at' => @updated_at,
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # Any dsr.* webhook.
    class DsrWebhookEvent
      attr_reader :data
      attr_reader :delivery
      # The event id; the same on every retry and replay, so a receiver can drop duplicates.
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      # Where the event was raised: "database" for an event raised when a record changes.
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      # The event type. Kept a string so a receiver built today still parses an event type added later.
      attr_reader :type
      # The webhook contract version, a date in YYYY-MM-DD form. A new version is announced when the contract changes.
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: DsrWebhookData.from_h(hash['data']),
          delivery: WebhookEventDelivery.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'origin' => @origin,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class DsrWebhookRegulation
      attr_reader :code
      attr_reader :id
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['code', 'id'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['code', 'id'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['code', 'id'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'code' => :code, 'id' => :id }.freeze

      def initialize(code: nil, id: nil, additional_properties: {})
        @code = code
        @id = id
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          code: hash['code'],
          id: hash['id'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'code' => @code,
          'id' => @id,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class DsrWebhookSubject
      attr_reader :email
      attr_reader :first_name
      attr_reader :last_name
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['email', 'first_name', 'last_name'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['email', 'first_name', 'last_name'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['email', 'first_name', 'last_name'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'email' => :email, 'first_name' => :first_name, 'last_name' => :last_name }.freeze

      def initialize(email: nil, first_name: nil, last_name: nil, additional_properties: {})
        @email = email
        @first_name = first_name
        @last_name = last_name
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          email: hash['email'],
          first_name: hash['first_name'],
          last_name: hash['last_name'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'email' => @email,
          'first_name' => @first_name,
          'last_name' => @last_name,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class InboundEvent
      # Consent events: consent item ID to true (granted) or false (withdrawn).
      attr_reader :decisions
      # Your own ID for the event. A resend with the same ID is not applied twice.
      attr_reader :event_id
      # Consent events: the person, by email or phone number.
      attr_reader :identifier
      # When it happened in your system. Defaults to now.
      attr_reader :occurred_at
      # dsr.status_update: the ID ConsentIQ shows for the request, such as DSR-0042.
      attr_reader :request_id
      # dsr.status_update: the new status.
      attr_reader :status
      # The endpoint must be set to accept this type.
      attr_reader :type

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['event_id', 'type'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['event_id', 'type'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'decisions' => :decisions, 'event_id' => :event_id, 'identifier' => :identifier, 'occurred_at' => :occurred_at, 'request_id' => :request_id, 'status' => :status, 'type' => :type }.freeze

      def initialize(decisions: nil, event_id: nil, identifier: nil, occurred_at: nil, request_id: nil, status: nil, type: nil)
        @decisions = decisions
        @event_id = event_id
        @identifier = identifier
        @occurred_at = occurred_at
        @request_id = request_id
        @status = status
        @type = type
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          decisions: hash['decisions'],
          event_id: hash['event_id'],
          identifier: InboundIdentifier.from_h(hash['identifier']),
          occurred_at: hash['occurred_at'],
          request_id: hash['request_id'],
          status: hash['status'],
          type: hash['type'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'event_id' => @event_id,
          'type' => @type,
        }.merge({
          'decisions' => @decisions,
          'identifier' => @identifier&.to_h,
          'occurred_at' => @occurred_at,
          'request_id' => @request_id,
          'status' => @status,
        }.compact)
      end
    end

    class InboundIdentifier
      attr_reader :type
      attr_reader :value

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['type', 'value'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['type', 'value'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'type' => :type, 'value' => :value }.freeze

      def initialize(type: nil, value: nil)
        @type = type
        @value = value
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          type: hash['type'],
          value: hash['value'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'type' => @type,
          'value' => @value,
        }.merge({
        }.compact)
      end
    end

    class InboundResponse
      attr_reader :duplicate
      # ConsentIQ's ID for the event.
      attr_reader :event_id
      attr_reader :status
      attr_reader :success

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['event_id', 'status', 'success'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['event_id', 'status', 'success'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'duplicate' => :duplicate, 'event_id' => :event_id, 'status' => :status, 'success' => :success }.freeze

      def initialize(duplicate: nil, event_id: nil, status: nil, success: nil)
        @duplicate = duplicate
        @event_id = event_id
        @status = status
        @success = success
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          duplicate: hash['duplicate'],
          event_id: hash['event_id'],
          status: hash['status'],
          success: hash['success'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'event_id' => @event_id,
          'status' => @status,
          'success' => @success,
        }.merge({
          'duplicate' => @duplicate,
        }.compact)
      end
    end

    # An RFC 9457 problem details body. Its HTTP status always matches errorCode.
    class Problem
      attr_reader :code
      # What went wrong, in a sentence.
      attr_reader :detail
      # The same text as detail, kept for clients that read it, or an ErrorReason.
      attr_reader :error
      # A stable code to branch on.
      attr_reader :error_code
      # The request field at fault, when there is one.
      attr_reader :field
      # The HTTP status code.
      attr_reader :status
      attr_reader :success
      # The HTTP status phrase, for example Not Found.
      attr_reader :title
      attr_reader :type

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['detail', 'error', 'errorCode', 'status', 'success', 'title', 'type'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['detail', 'error', 'errorCode', 'status', 'success', 'title', 'type'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'code' => :code, 'detail' => :detail, 'error' => :error, 'errorCode' => :error_code, 'field' => :field, 'status' => :status, 'success' => :success, 'title' => :title, 'type' => :type }.freeze

      def initialize(code: nil, detail: nil, error: nil, error_code: nil, field: nil, status: nil, success: nil, title: nil, type: nil)
        @code = code
        @detail = detail
        @error = error
        @error_code = error_code
        @field = field
        @status = status
        @success = success
        @title = title
        @type = type
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          code: hash['code'],
          detail: hash['detail'],
          error: hash['error'],
          error_code: hash['errorCode'],
          field: hash['field'],
          status: hash['status'],
          success: hash['success'],
          title: hash['title'],
          type: hash['type'],
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'detail' => @detail,
          'error' => @error,
          'errorCode' => @error_code,
          'status' => @status,
          'success' => @success,
          'title' => @title,
          'type' => @type,
        }.merge({
          'code' => @code,
          'field' => @field,
        }.compact)
      end
    end

    class WebhookDeliveryInfo
      attr_reader :id
      # Null when the test is sent before the endpoint is saved.
      attr_reader :subscription_id
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['id', 'subscription_id'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['id', 'subscription_id'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['id'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'id' => :id, 'subscription_id' => :subscription_id }.freeze

      def initialize(id: nil, subscription_id: nil, additional_properties: {})
        @id = id
        @subscription_id = subscription_id
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          id: hash['id'],
          subscription_id: hash['subscription_id'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'id' => @id,
          'subscription_id' => @subscription_id,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # Any webhook, read without knowing its type: the fallback for an event type added after this SDK was built.
    class WebhookEvent
      attr_reader :data
      attr_reader :delivery
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'id', 'occurred_at', 'organization_id', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'id', 'occurred_at', 'organization_id', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: hash['data'],
          delivery: WebhookDeliveryInfo.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
          'delivery' => @delivery&.to_h,
          'origin' => @origin,
          'sent_at' => @sent_at,
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class WebhookEventDelivery
      attr_reader :id
      attr_reader :subscription_id
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['id', 'subscription_id'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['id', 'subscription_id'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['id', 'subscription_id'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'id' => :id, 'subscription_id' => :subscription_id }.freeze

      def initialize(id: nil, subscription_id: nil, additional_properties: {})
        @id = id
        @subscription_id = subscription_id
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          id: hash['id'],
          subscription_id: hash['subscription_id'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'id' => @id,
          'subscription_id' => @subscription_id,
        }.merge({
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    class WebhookTestData
      attr_reader :consent_method
      attr_reader :consent_record_id
      attr_reader :geo_country
      attr_reader :message
      attr_reader :regulation_applied
      attr_reader :subject_email_hash
      attr_reader :subject_id
      attr_reader :test
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['consent_method', 'consent_record_id', 'geo_country', 'message', 'regulation_applied', 'subject_email_hash', 'subject_id', 'test'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['message', 'test'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['message', 'test'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'consent_method' => :consent_method, 'consent_record_id' => :consent_record_id, 'geo_country' => :geo_country, 'message' => :message, 'regulation_applied' => :regulation_applied, 'subject_email_hash' => :subject_email_hash, 'subject_id' => :subject_id, 'test' => :test }.freeze

      def initialize(consent_method: nil, consent_record_id: nil, geo_country: nil, message: nil, regulation_applied: nil, subject_email_hash: nil, subject_id: nil, test: nil, additional_properties: {})
        @consent_method = consent_method
        @consent_record_id = consent_record_id
        @geo_country = geo_country
        @message = message
        @regulation_applied = regulation_applied
        @subject_email_hash = subject_email_hash
        @subject_id = subject_id
        @test = test
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          consent_method: hash['consent_method'],
          consent_record_id: hash['consent_record_id'],
          geo_country: hash['geo_country'],
          message: hash['message'],
          regulation_applied: hash['regulation_applied'],
          subject_email_hash: hash['subject_email_hash'],
          subject_id: hash['subject_id'],
          test: hash['test'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'message' => @message,
          'test' => @test,
        }.merge({
          'consent_method' => @consent_method,
          'consent_record_id' => @consent_record_id,
          'geo_country' => @geo_country,
          'regulation_applied' => @regulation_applied,
          'subject_email_hash' => @subject_email_hash,
          'subject_id' => @subject_id,
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end

    # The webhook.test event, sent on demand to check an endpoint. Nobody subscribes to it.
    class WebhookTestEvent
      attr_reader :data
      attr_reader :delivery
      attr_reader :id
      attr_reader :occurred_at
      attr_reader :organization_id
      attr_reader :origin
      attr_reader :sent_at
      attr_reader :source
      attr_reader :type
      attr_reader :version
      # Fields the spec does not name, kept as received.
      attr_reader :additional_properties

      KNOWN_KEYS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'origin', 'sent_at', 'source', 'type', 'version'].freeze

      # The keys this object always has, by their wire names. A required key may still hold null where the field is nullable.
      REQUIRED_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'sent_at', 'source', 'type', 'version'].freeze

      # The required keys that are never null, by their wire names: the required fields the spec does not make nullable.
      NON_NULL_FIELDS = ['data', 'delivery', 'id', 'occurred_at', 'organization_id', 'sent_at', 'source', 'type', 'version'].freeze

      # Each wire key and the attribute that holds it.
      ATTRIBUTE_MAP = { 'data' => :data, 'delivery' => :delivery, 'id' => :id, 'occurred_at' => :occurred_at, 'organization_id' => :organization_id, 'origin' => :origin, 'sent_at' => :sent_at, 'source' => :source, 'type' => :type, 'version' => :version }.freeze

      def initialize(data: nil, delivery: nil, id: nil, occurred_at: nil, organization_id: nil, origin: nil, sent_at: nil, source: nil, type: nil, version: nil, additional_properties: {})
        @data = data
        @delivery = delivery
        @id = id
        @occurred_at = occurred_at
        @organization_id = organization_id
        @origin = origin
        @sent_at = sent_at
        @source = source
        @type = type
        @version = version
        @additional_properties = additional_properties
      end

      # Reads a decoded JSON object with string keys; returns nil for nil.
      def self.from_h(hash)
        return nil if hash.nil?

        new(
          data: WebhookTestData.from_h(hash['data']),
          delivery: WebhookDeliveryInfo.from_h(hash['delivery']),
          id: hash['id'],
          occurred_at: hash['occurred_at'],
          organization_id: hash['organization_id'],
          origin: hash['origin'],
          sent_at: hash['sent_at'],
          source: hash['source'],
          type: hash['type'],
          version: hash['version'],
          additional_properties: hash.reject { |key, _| KNOWN_KEYS.include?(key) },
        )
      end

      # The JSON object to send. A required field is always written, as nil when unset; an optional one only when set.
      def to_h
        {
          'data' => @data&.to_h,
          'delivery' => @delivery&.to_h,
          'id' => @id,
          'occurred_at' => @occurred_at,
          'organization_id' => @organization_id,
          'sent_at' => @sent_at,
          'source' => @source,
          'type' => @type,
          'version' => @version,
        }.merge({
          'origin' => @origin,
        }.compact).merge(@additional_properties) { |_, known, _| known }
      end
    end
  end
end
