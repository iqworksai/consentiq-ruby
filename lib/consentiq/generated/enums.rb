# Code generated from the ConsentIQ OpenAPI spec. DO NOT EDIT.
# frozen_string_literal: true

module ConsentIQ
  module Generated
    # Sent as code on a 409 from collect with an Idempotency-Key. idempotency_in_progress: try again shortly. idempotency_key_reused: the key was used for a different request.
    module ConflictCode
      IDEMPOTENCY_IN_PROGRESS = 'idempotency_in_progress'
      IDEMPOTENCY_KEY_REUSED = 'idempotency_key_reused'

      ALL = [IDEMPOTENCY_IN_PROGRESS, IDEMPOTENCY_KEY_REUSED].freeze
    end

    module ConsentVariant
      ADULT = 'adult'
      CHILD = 'child'

      ALL = [ADULT, CHILD].freeze
    end

    module DecisionStatus
      DENIED = 'denied'
      GRANTED = 'granted'

      ALL = [DENIED, GRANTED].freeze
    end

    # Every errorCode the endpoints here send. Each operation lists its own under x-error-codes.
    module ErrorCode
      CAPTCHA_FAILED = 'CAPTCHA_FAILED'
      CAPTCHA_REQUIRED = 'CAPTCHA_REQUIRED'
      CONFLICT = 'CONFLICT'
      FORBIDDEN = 'FORBIDDEN'
      IDENTITY_NOT_VERIFIED = 'IDENTITY_NOT_VERIFIED'
      INTERNAL_ERROR = 'INTERNAL_ERROR'
      INVALID_INPUT = 'INVALID_INPUT'
      MISSING_REQUIRED_FIELD = 'MISSING_REQUIRED_FIELD'
      NOT_FOUND = 'NOT_FOUND'
      ORIGIN_NOT_ALLOWED = 'ORIGIN_NOT_ALLOWED'
      PAYLOAD_TOO_LARGE = 'PAYLOAD_TOO_LARGE'
      RATE_LIMITED = 'RATE_LIMITED'
      SERVICE_UNAVAILABLE = 'SERVICE_UNAVAILABLE'
      UNAUTHORIZED = 'UNAUTHORIZED'
      VALIDATION_ERROR = 'VALIDATION_ERROR'

      ALL = [CAPTCHA_FAILED, CAPTCHA_REQUIRED, CONFLICT, FORBIDDEN, IDENTITY_NOT_VERIFIED, INTERNAL_ERROR, INVALID_INPUT, MISSING_REQUIRED_FIELD, NOT_FOUND, ORIGIN_NOT_ALLOWED, PAYLOAD_TOO_LARGE, RATE_LIMITED, SERVICE_UNAVAILABLE, UNAUTHORIZED, VALIDATION_ERROR].freeze
    end

    # A machine-readable error value some answers carry in place of prose. captcha_required: show a captcha and send the same request again with captchaToken.
    module ErrorReason
      CAPTCHA_REQUIRED = 'captcha_required'

      ALL = [CAPTCHA_REQUIRED].freeze
    end

    module IdentifierType
      EMAIL = 'email'
      PHONE = 'phone'

      ALL = [EMAIL, PHONE].freeze
    end

    module InboundDsrStatus
      COMPLETED = 'Completed'
      REJECTED = 'Rejected'

      ALL = [COMPLETED, REJECTED].freeze
    end

    module InboundEventType
      CONSENT_ASSERTED = 'consent.asserted'
      CONSENT_WITHDRAWN = 'consent.withdrawn'
      DSR_STATUS_UPDATE = 'dsr.status_update'

      ALL = [CONSENT_ASSERTED, CONSENT_WITHDRAWN, DSR_STATUS_UPDATE].freeze
    end

    module InboundStatus
      ACCEPTED = 'accepted'
      APPLIED = 'applied'
      IGNORED = 'ignored'

      ALL = [ACCEPTED, APPLIED, IGNORED].freeze
    end

    module ServerChannel
      API = 'api'
      CHATBOT = 'chatbot'
      IVR = 'ivr'

      ALL = [API, CHATBOT, IVR].freeze
    end

    module TextDirection
      LTR = 'ltr'
      RTL = 'rtl'

      ALL = [LTR, RTL].freeze
    end

    # The state of one purpose, category or channel decision: granted, denied, or withdrawn after it was granted.
    module WebhookDecisionStatus
      DENIED = 'denied'
      GRANTED = 'granted'
      WITHDRAWN = 'withdrawn'

      ALL = [DENIED, GRANTED, WITHDRAWN].freeze
    end

    # Why a receiver refuses a webhook. The SDK test vectors use these as their expected outcomes.
    module WebhookVerificationFailure
      INVALID_PAYLOAD = 'invalid_payload'
      MALFORMED_SIGNATURE = 'malformed_signature'
      MISSING_SIGNATURE = 'missing_signature'
      SIGNATURE_MISMATCH = 'signature_mismatch'
      TIMESTAMP_OUT_OF_TOLERANCE = 'timestamp_out_of_tolerance'

      ALL = [INVALID_PAYLOAD, MALFORMED_SIGNATURE, MISSING_SIGNATURE, SIGNATURE_MISMATCH, TIMESTAMP_OUT_OF_TOLERANCE].freeze
    end
  end
end
