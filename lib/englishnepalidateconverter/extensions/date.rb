# frozen_string_literal: true

require "date"
require_relative "../converter"

# Extension to Ruby's Date class to add Bikram Sambat conversion methods
class Date
  def to_bs
    EnglishNepaliDateConverter::Converter.to_bs(self)
  end
end
