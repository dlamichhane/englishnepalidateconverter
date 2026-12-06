# frozen_string_literal: true

RSpec.describe EnglishNepaliDateConverter do
  it "should be a valid version" do
    expect(EnglishNepaliDateConverter::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
  end
end
