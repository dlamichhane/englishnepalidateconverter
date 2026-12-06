# frozen_string_literal: true

$LOAD_PATH << File.dirname(__FILE__)

require_relative "englishnepalidateconverter/version"
require "date"
require_relative "englishnepalidateconverter/errors"
require_relative "englishnepalidateconverter/bs_date"
require_relative "englishnepalidateconverter/bs_calendar"
require_relative "englishnepalidateconverter/converter"
require_relative "englishnepalidateconverter/extensions/date"
require_relative "englishnepalidateconverter/extensions/integer"

BSDate = EnglishNepaliDateConverter::BSDate
DateOutOfRangeError = EnglishNepaliDateConverter::DateOutOfRangeError
BSDateOutOfRangeError = EnglishNepaliDateConverter::BSDateOutOfRangeError
