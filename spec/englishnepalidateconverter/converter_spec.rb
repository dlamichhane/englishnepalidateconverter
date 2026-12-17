# frozen_string_literal: true

require "spec_helper"

describe EnglishNepaliDateConverter::Converter do
  def bs_parts(bs_date)
    [bs_date.year, bs_date.month, bs_date.day]
  end

  describe ".to_bs" do
    it "converts an AD date to a BS date" do
      result = described_class.to_bs(Date.new(2025, 9, 3))

      expect(result).to be_a(EnglishNepaliDateConverter::BSDate)
      expect(bs_parts(result)).to eq([2082, 5, 18])
    end

    it "converts the first supported AD date" do
      expect(bs_parts(described_class.to_bs(Date.new(1943, 4, 14)))).to eq([2000, 1, 1])
    end

    it "converts the last supported AD date" do
      expect(bs_parts(described_class.to_bs(Date.new(2034, 4, 13)))).to eq([2090, 12, 30])
    end

    it "converts 2027-01-21 to 7 Magh 2083" do
      expect(bs_parts(described_class.to_bs(Date.new(2027, 1, 21)))).to eq([2083, 10, 7])
    end

    it "converts a DateTime late on the last supported day" do
      expect(bs_parts(described_class.to_bs(DateTime.new(2034, 4, 13, 23)))).to eq([2090, 12, 30])
    end

    it "raises DateOutOfRangeError before the supported range" do
      expect { described_class.to_bs(Date.new(1943, 4, 13)) }
        .to raise_error(EnglishNepaliDateConverter::DateOutOfRangeError)
    end

    it "raises DateOutOfRangeError after the supported range" do
      expect { described_class.to_bs(Date.new(2034, 4, 14)) }
        .to raise_error(EnglishNepaliDateConverter::DateOutOfRangeError)
    end
  end

  describe ".to_ad" do
    it "converts a BSDate to an AD date" do
      result = described_class.to_ad(EnglishNepaliDateConverter::BSDate.new(2082, 5, 18))

      expect(result).to eq(Date.new(2025, 9, 3))
    end

    it "uses the published 2081-2083 month lengths" do
      expect(described_class.to_ad(2083, 10, 7)).to eq(Date.new(2027, 1, 21))
      expect(described_class.to_ad(2083, 10, 1)).to eq(Date.new(2027, 1, 15))
      expect(described_class.to_ad(2083, 9, 30)).to eq(Date.new(2027, 1, 14))
      expect(described_class.to_ad(2083, 8, 1)).to eq(Date.new(2026, 11, 17))
      expect(described_class.to_ad(2082, 10, 1)).to eq(Date.new(2026, 1, 15))
      expect(described_class.to_ad(2081, 2, 32)).to eq(Date.new(2024, 6, 14))
    end

    it "converts year, month and day arguments to an AD date" do
      expect(described_class.to_ad(2070, 10, 3)).to eq(Date.new(2014, 1, 17))
    end

    it "converts the first supported BS date" do
      expect(described_class.to_ad(2000, 1, 1)).to eq(Date.new(1943, 4, 14))
    end

    it "converts the last supported BS date" do
      expect(described_class.to_ad(2090, 12, 30)).to eq(Date.new(2034, 4, 13))
    end

    it "raises BSDateOutOfRangeError for a year outside the table" do
      expect { described_class.to_ad(1999, 12, 30) }
        .to raise_error(EnglishNepaliDateConverter::BSDateOutOfRangeError)
    end

    it "raises BSDateOutOfRangeError for an invalid month" do
      expect { described_class.to_ad(2080, 13, 1) }
        .to raise_error(EnglishNepaliDateConverter::BSDateOutOfRangeError)
    end

    it "raises BSDateOutOfRangeError for a day that does not exist in the month" do
      expect { described_class.to_ad(2090, 12, 31) }
        .to raise_error(EnglishNepaliDateConverter::BSDateOutOfRangeError)
    end
  end
end
