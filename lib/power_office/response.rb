module PowerOffice
  # Lists answer an empty 204 when there is nothing to return. ProblemDetails
  # keys are documented both PascalCase and camelCase.
  class Response
    TEXT_ERROR = /^\s*-- ([\w.\[\]]+): (.*)$/

    attr_reader :status, :headers, :data

    def initialize(status:, body:, headers: {})
      @status = status
      @headers = headers.to_h { |name, values| [name.to_s.downcase, Array(values)] }
      @data = (status == 204) ? [] : parse(body)
    end

    def success?
      status.between?(200, 299)
    end

    def pagination
      header = headers["x-pagination"]&.first
      header && JSON.parse(header)
    rescue JSON::ParserError
      nil
    end

    def error_message
      case data
      when Hash
        problem("detail") || problem("title") || data["error_description"] || data["error"]
      when String
        data
      end
    end

    # The number of pages a list has, 0 for an empty 204.
    def total_pages
      return 0 if status == 204

      pagination.to_h.fetch("totalPages", 0).to_i
    end

    # Each field PowerOffice named, with its messages. PowerOffice names them in
    # three shapes: ProblemDetails `errors` by field, a bare array of
    # `{PropertyName, ErrorMessage}`, or a plain-text FluentValidation message
    # with a " -- Field: message" line for each.
    def validation_errors
      case data
      when Hash
        errors = problem("errors")
        errors.is_a?(Array) ? property_errors(errors) : errors || {}
      when Array
        property_errors(data)
      when String
        text_errors(data)
      else
        {}
      end
    end

    private

    def problem(key)
      data[key] || data[key.capitalize]
    end

    def property_errors(errors)
      errors.grep(Hash).each_with_object({}) do |error, fields|
        field = error["PropertyName"] || error["propertyName"]
        next unless field

        (fields[field] ||= []) << (error["ErrorMessage"] || error["errorMessage"])
      end
    end

    def text_errors(text)
      text.scan(TEXT_ERROR).each_with_object({}) do |(field, message), fields|
        (fields[field] ||= []) << message.strip
      end
    end

    def parse(raw)
      return nil if raw.to_s.strip.empty?

      JSON.parse(raw)
    rescue JSON::ParserError
      raw
    end
  end
end
