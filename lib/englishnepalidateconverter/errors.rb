# frozen_string_literal: true

module EnglishNepaliDateConverter
  class Error < StandardError; end

  # Date out of range error
  class DateOutOfRangeError < Error
    def initialize(message = "Date out of range")
      super(message)
    end
  end

  # BS Date out of range error
  class BSDateOutOfRangeError < Error
    def initialize(message = "BS Date out of range")
      super(message)
    end
  end
end
