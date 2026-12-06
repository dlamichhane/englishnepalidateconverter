# frozen_string_literal: true

require_relative "bs_calendar"
require_relative "converter"

module EnglishNepaliDateConverter
  # Base BS Date class
  class BSDate
    include BSCalendar

    attr_reader :year, :month, :day

    def initialize(year = nil, month = nil, day = nil)
      if year && month && day
        @year = year
        @month = month
        @day = day
      else
        # No arguments provided, use current AD date and convert to BS
        bs = Converter.to_bs(Date.today)
        @year = bs.year
        @month = bs.month
        @day = bs.day
      end
    end

    def to_nepali
      "#{month_name} #{day.to_nepali}, #{year.to_nepali}"
    end

    # Convert Bikram Sambat date to Anno Domini (Gregorian) date
    def to_ad
      Converter.to_ad(self)
    end

    # Convert Anno Domini (Gregorian) date to Bikram Sambat date
    def self.from_ad(ad_date)
      Converter.to_bs(ad_date)
    end

    def month_name(romanized: false)
      romanized ? MONTHS.values[@month - 1] : MONTHS.keys[@month - 1]
    end

    def day_name(romanized: nil, localized: nil)
      if [romanized, localized].reject { |v| v.nil? || v == false }.size > 1
        raise ArgumentError, "You must provide exactly one of :romanized or :localized"
      end

      ad_date = to_ad

      return WEEKDAYS.values[ad_date.wday] if romanized
      return Date::DAYNAMES[ad_date.wday] if localized

      WEEKDAYS.keys[ad_date.wday]
    end
  end
end
