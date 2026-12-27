# frozen_string_literal: true

module ConsentIQ
  # @api private
  #
  # Mixed into every object that holds an API key or secret, so inspect, pp, Marshal and YAML never
  # write one out.
  module SecretHolder
    def inspect
      details = inspect_details
      "#<#{self.class.name}#{" #{details}" unless details.empty?}>"
    end

    def pretty_print(printer)
      printer.text(inspect)
    end

    def marshal_dump
      raise TypeError, "#{self.class.name} holds secrets and cannot be serialized"
    end

    def encode_with(_coder)
      raise TypeError, "#{self.class.name} holds secrets and cannot be serialized"
    end

    private

    def inspect_details
      ''
    end
  end
end
