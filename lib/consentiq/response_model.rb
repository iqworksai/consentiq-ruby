# frozen_string_literal: true

module ConsentIQ
  # @api private
  #
  # Reads a 2xx answer into its generated model and checks every required field, at the top level and
  # in every nested model, against the generated REQUIRED_FIELDS; one in NON_NULL_FIELDS may not be null.
  module ResponseModel
    # An answer that does not fit its model.
    class Mismatch < StandardError; end

    module_function

    def read(model, hash)
      object = begin
        model.from_h(hash)
      rescue NoMethodError, TypeError, ArgumentError
        raise Mismatch, "ConsentIQ's answer does not fit #{model.name.split('::').last}"
      end
      check(object, hash, model.name.split('::').last)
      object
    end

    def check(object, hash, path)
      raise Mismatch, "ConsentIQ's answer has no object at #{path}" unless hash.is_a?(Hash)

      refuse('is missing', object.class::REQUIRED_FIELDS.reject { |key| hash.key?(key) }, path)
      refuse('has null at', object.class::NON_NULL_FIELDS.select { |key| hash[key].nil? }, path)
      object.class::ATTRIBUTE_MAP.each do |key, attribute|
        check_nested(object.public_send(attribute), hash[key], "#{path}.#{key}") if hash.key?(key)
      end
    end

    def refuse(problem, keys, path)
      raise Mismatch, "ConsentIQ's answer #{problem} #{keys.map { |k| "#{path}.#{k}" }.join(', ')}" if keys.any?
    end

    def check_nested(nested, value, path)
      if model?(nested)
        check(nested, value, path)
      elsif nested.is_a?(Array)
        nested.each_with_index { |item, index| check_nested(item, value[index], "#{path}[#{index}]") }
      elsif nested.is_a?(Hash) && nested.values.any? { |item| model?(item) }
        nested.each { |name, item| check_nested(item, value[name], "#{path}.#{name}") }
      end
    end

    def model?(value)
      value.class.const_defined?(:REQUIRED_FIELDS, false)
    end
  end
end
