# frozen_string_literal: true

require "date"
require_relative "bs_calendar"
require_relative "bs_date"
require_relative "errors"

module EnglishNepaliDateConverter
  # Converts dates between the Gregorian (AD) and Bikram Sambat (BS) calendars.
  class Converter
    include BSCalendar

    AD_RANGE = (EPOCH_AD..(EPOCH_AD + MONTH_DAYS.values.sum(&:sum) - 1))
    BS_RANGE = (EPOCH_BS..[MONTH_DAYS.keys.last, 12, MONTH_DAYS.values.last.last])

    class << self
      # Convert an AD date (Date, DateTime or Time) to a BSDate.
      # Raises DateOutOfRangeError outside the supported range.
      def to_bs(ad_date)
        ad_date = ad_date.to_date
        unless AD_RANGE.cover?(ad_date)
          raise DateOutOfRangeError,
                "Date #{ad_date} is out of supported AD Range (#{AD_RANGE.begin} - #{AD_RANGE.end})"
        end

        year, month, day = jd_to_bs(ad_date.jd)
        BSDate.new(year, month, day)
      end

      # Convert a BS date to an AD Date. Accepts a BSDate or year, month, day.
      # Raises BSDateOutOfRangeError if the BS date does not exist in the table.
      def to_ad(*args)
        year, month, day = bs_parts(*args)
        validate_bs!(year, month, day)
        Date.jd(bs_to_jd(year, month, day))
      end

      private

      def bs_parts(*args)
        case args
        in [BSDate => bs_date] then [bs_date.year, bs_date.month, bs_date.day]
        in [Integer, Integer, Integer] then args
        else raise ArgumentError, "Expected a BSDate or year, month, day integers"
        end
      end

      def validate_bs!(year, month, day)
        return if MONTH_DAYS.key?(year) && (1..12).cover?(month) && (1..MONTH_DAYS[year][month - 1]).cover?(day)

        raise BSDateOutOfRangeError,
              "BS date #{year}-#{month}-#{day} is out of supported range " \
              "(#{BS_RANGE.begin.join("-")} - #{BS_RANGE.end.join("-")})"
      end

      def bs_to_jd(year, month, day)
        days_in_prior_years = (EPOCH_BS[0]...year).sum { |y| MONTH_DAYS[y].sum }
        days_in_prior_months = MONTH_DAYS[year].first(month - 1).sum

        EPOCH_JD + days_in_prior_years + days_in_prior_months + (day - 1)
      end

      def jd_to_bs(julian_day)
        year = EPOCH_BS[0]
        remaining_days = julian_day - EPOCH_JD

        while remaining_days >= MONTH_DAYS[year].sum
          remaining_days -= MONTH_DAYS[year].sum
          year += 1
        end

        month = 1
        MONTH_DAYS[year].each do |days_in_month|
          break if remaining_days < days_in_month

          remaining_days -= days_in_month
          month += 1
        end

        [year, month, remaining_days + 1]
      end
    end
  end
end
