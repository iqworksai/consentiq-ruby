# frozen_string_literal: true

module ConsentIQ
  # A request ConsentIQ refused, or one that got no usable answer.
  #
  # +error_code+ is an API errorCode (see {ERROR_CODES}), or one the SDK sets itself: +TIMEOUT+,
  # +NETWORK_ERROR+, +INVALID_RESPONSE+ or +HTTP_ERROR+.
  class Error < StandardError
    # @return [Integer] the HTTP status, or 0 when no answer arrived
    attr_reader :status
    # @return [String]
    attr_reader :error_code
    # @return [String, nil] why a 409 was refused, one of {Generated::ConflictCode::ALL}, such as
    #   +idempotency_key_reused+
    attr_reader :conflict_code
    # @return [String, nil] the input field the error is about
    attr_reader :field
    # @return [Hash, nil] the decoded problem body
    attr_reader :body
    # @return [String, nil] the key consents.record sent. Call it again with this key and the same
    #   input to avoid a second record.
    attr_reader :idempotency_key

    # @api private
    def initialize(message, status:, error_code:, may_have_succeeded:, conflict_code: nil, field: nil, body: nil,
                   idempotency_key: nil)
      super(message)
      @status = status
      @error_code = error_code
      @conflict_code = conflict_code
      @field = field
      @body = body
      @may_have_succeeded = may_have_succeeded
      @idempotency_key = idempotency_key
    end

    # @return [Boolean] true when this request, or an earlier attempt at it, may have been recorded
    #   before it failed
    def may_have_succeeded?
      @may_have_succeeded
    end
    alias may_have_succeeded may_have_succeeded?

    # @api private
    def self.from_response(status, body, may_have_succeeded:, idempotency_key:)
      problem = Generated::Problem.from_h(body || {})
      new(
        problem.detail || problem.error || "ConsentIQ answered #{status}",
        status: status,
        error_code: problem.error_code || 'HTTP_ERROR',
        conflict_code: problem.code.is_a?(String) ? problem.code : nil,
        field: problem.field,
        body: body,
        may_have_succeeded: may_have_succeeded,
        idempotency_key: idempotency_key
      )
    end
  end

  # A webhook that did not verify. +reason+ is one of the {WebhookVerificationFailure} values:
  # +missing_signature+, +malformed_signature+, +timestamp_out_of_tolerance+, +signature_mismatch+ or
  # +invalid_payload+.
  class WebhookVerificationError < StandardError
    # @return [String] one of {WebhookVerificationFailure::ALL}
    attr_reader :reason

    # @api private
    def initialize(reason, message)
      super(message)
      @reason = reason
    end
  end
end
