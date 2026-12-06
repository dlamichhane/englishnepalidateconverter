# EnglishNepaliDateConverter

[![CI](https://github.com/dlamichhane/englishnepalidateconverter/actions/workflows/ci.yml/badge.svg)](https://github.com/dlamichhane/englishnepalidateconverter/actions/workflows/ci.yml)
[![Gem Version](https://badge.fury.io/rb/englishnepalidateconverter.svg)](https://rubygems.org/gems/englishnepalidateconverter)

A dependency-free Ruby gem that converts dates between the Gregorian calendar (AD) and the Bikram Sambat calendar (BS), Nepal's official calendar. It can also format BS dates in Nepali script, with month and weekday names in Nepali, romanized Nepali or English.

```ruby
require "englishnepalidateconverter"

Converter = EnglishNepaliDateConverter::Converter

Converter.to_bs(Date.new(2014, 1, 17)).to_nepali  # => "माघ ३, २०७०"
Converter.to_ad(2070, 10, 3)                      # => #<Date: 2014-01-17>
```

## Contents

- [Features](#features)
- [Supported date range](#supported-date-range)
- [Installation](#installation)
- [Usage](#usage)
  - [The converter](#the-converter)
  - [Convert BS to AD](#convert-bs-to-ad)
  - [Convert AD to BS](#convert-ad-to-bs)
  - [Today's date in BS](#todays-date-in-bs)
  - [Month and weekday names](#month-and-weekday-names)
  - [Nepali digits](#nepali-digits)
  - [Error handling](#error-handling)
- [API reference](#api-reference)
- [Development](#development)
- [Contributing](#contributing)
- [License](#license)

## Features

- Convert BS to AD and AD to BS.
- Get today's date in BS.
- Month names in Nepali (`माघ`) or romanized Nepali (`Magh`).
- Weekday names in Nepali (`शुक्रबार`), romanized Nepali (`Shukrabar`) or English (`Friday`).
- Full Nepali date strings such as `माघ ३, २०७०`.
- Convert any integer to Nepali digits (`2070` → `२०७०`).
- No runtime dependencies. It uses only Ruby's standard `Date` library.

## Supported date range

Conversion uses a built-in table of BS month lengths, so it only works within this range:

| Direction | From       | To         |
| --------- | ---------- | ---------- |
| AD → BS   | 1943-04-14 | 2034-04-13 |
| BS → AD   | 2000-01-01 | 2090-12-30 |

Dates outside this range raise an error. See [Error handling](#error-handling).

## Installation

Requires Ruby 4.0 or newer. Version 1.0.0 on RubyGems still supports Ruby 3.4.

Add the gem to your application's `Gemfile`:

```ruby
gem "englishnepalidateconverter"
```

Then run:

```sh
bundle install
```

Or install it directly:

```sh
gem install englishnepalidateconverter
```

## Usage

Require the gem once. It loads `date` for you:

```ruby
require "englishnepalidateconverter"
```

### The converter

`EnglishNepaliDateConverter::Converter` handles both directions in one place:

```ruby
Converter = EnglishNepaliDateConverter::Converter

Converter.to_bs(Date.new(2025, 9, 3))     # => BSDate 2082-05-18
Converter.to_ad(BSDate.new(2082, 5, 18))  # => #<Date: 2025-09-03>
Converter.to_ad(2082, 5, 18)              # => #<Date: 2025-09-03>
```

Both methods check that the date is within the [supported range](#supported-date-range). `Date#to_bs`, `BSDate#to_ad` and `BSDate.from_ad`, described below, are shortcuts that call the converter.

### Convert BS to AD

Create a `BSDate` from a year, month and day, then call `to_ad`. It returns a standard Ruby `Date`:

```ruby
bs_date = BSDate.new(2070, 10, 3)

ad_date = bs_date.to_ad       # => #<Date: 2014-01-17>
ad_date.to_s                  # => "2014-01-17"
ad_date.strftime("%d %B %Y")  # => "17 January 2014"
```

Months are numbered 1 to 12, with 1 being Baisakh. See the [month table](#months).

### Convert AD to BS

Call `to_bs` on any `Date`:

```ruby
bs_date = Date.new(2014, 1, 17).to_bs

bs_date.year   # => 2070
bs_date.month  # => 10
bs_date.day    # => 3
```

`BSDate.from_ad(date)` does the same conversion.

### Today's date in BS

Call `BSDate.new` with no arguments to get today's date in BS:

```ruby
today = BSDate.new
today.to_nepali  # => e.g. "मंसिर २१, २०८३"
```

### Month and weekday names

```ruby
bs_date = BSDate.new(2070, 10, 3)

bs_date.month_name                   # => "माघ"
bs_date.month_name(romanized: true)  # => "Magh"

bs_date.day_name                     # => "शुक्रबार"
bs_date.day_name(romanized: true)    # => "Shukrabar"
bs_date.day_name(localized: true)    # => "Friday"

bs_date.to_nepali                    # => "माघ ३, २०७०"
```

`day_name` takes either `romanized: true` or `localized: true`, not both at once.

#### Months

| #   | Nepali  | Romanized |
| --- | ------- | --------- |
| 1   | बैशाख   | Baisakh   |
| 2   | जेठ     | Jeth      |
| 3   | असार    | Asar      |
| 4   | श्रावण  | Shrawan   |
| 5   | भाद्र   | Bhadra    |
| 6   | आश्विन  | Ashwin    |
| 7   | कार्तिक | Kartik    |
| 8   | मंसिर   | Mangsir   |
| 9   | पुष     | Poush     |
| 10  | माघ     | Magh      |
| 11  | फाल्गुण | Falgun    |
| 12  | चैत     | Chaitra   |

#### Weekdays

| English   | Nepali   | Romanized |
| --------- | -------- | --------- |
| Sunday    | आइतबार   | Aaitabar  |
| Monday    | सोमबार   | Sombar    |
| Tuesday   | मंगलवार  | Mangalbar |
| Wednesday | बुधबार   | Budhbar   |
| Thursday  | बिहीबार  | Bihibar   |
| Friday    | शुक्रबार | Shukrabar |
| Saturday  | शनिवार   | Shanibar  |

### Nepali digits

The gem adds `to_nepali` to `Integer`, which returns the number written in Nepali digits:

```ruby
2070.to_nepali  # => "२०७०"
16.to_nepali    # => "१६"
-5.to_nepali    # => "-५"
```

### Error handling

All of the gem's errors inherit from `EnglishNepaliDateConverter::Error`, so you can catch them all with one `rescue`:

| Error                   | Raised when                                                                                                                                                                                |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `DateOutOfRangeError`   | `Converter.to_bs` (or `Date#to_bs`, `BSDate.from_ad`) gets a date outside 1943-04-14 to 2034-04-13.                                                                                        |
| `BSDateOutOfRangeError` | `Converter.to_ad` or `BSDate#to_ad` (and methods that use it, such as `day_name`) gets a year outside 2000 to 2090, a month outside 1 to 12, or a day that doesn't exist in that BS month. |

```ruby
begin
  Date.new(1900, 1, 1).to_bs
rescue EnglishNepaliDateConverter::Error => e
  puts e.message
  # => "Date 1900-01-01 is out of supported AD Range (1943-04-14 - 2034-04-13)"
end
```

`BSDate.new` doesn't check its arguments when you create it. An invalid date raises an error only when you convert it or ask for its weekday.

## API reference

`Converter` lives only inside `EnglishNepaliDateConverter`. `BSDate`, `DateOutOfRangeError` and `BSDateOutOfRangeError` are available at the top level, and also inside `EnglishNepaliDateConverter`.

| Method                                                            | Returns   | Description                                          |
| ----------------------------------------------------------------- | --------- | ---------------------------------------------------- |
| `Converter.to_bs(date)`                                           | `BSDate`  | Converts a `Date` to BS, with a range check.         |
| `Converter.to_ad(bs_date)` or `Converter.to_ad(year, month, day)` | `Date`    | Converts a BS date to AD, with a range check.        |
| `BSDate.new(year, month, day)`                                    | `BSDate`  | A BS date. Not validated until it is used.           |
| `BSDate.new`                                                      | `BSDate`  | Today's date in BS.                                  |
| `BSDate.from_ad(date)`                                            | `BSDate`  | Same as `Converter.to_bs`.                           |
| `BSDate#year`, `#month`, `#day`                                   | `Integer` | Parts of the BS date.                                |
| `BSDate#to_ad`                                                    | `Date`    | Converts to AD.                                      |
| `BSDate#month_name(romanized: false)`                             | `String`  | Month name in Nepali, or romanized Nepali.           |
| `BSDate#day_name(romanized: nil, localized: nil)`                 | `String`  | Weekday name in Nepali, romanized Nepali or English. |
| `BSDate#to_nepali`                                                | `String`  | Formatted date, e.g. `"माघ ३, २०७०"`.                |
| `Date#to_bs`                                                      | `BSDate`  | Same as `Converter.to_bs`.                           |
| `Integer#to_nepali`                                               | `String`  | The number in Nepali digits.                         |

## Development

After cloning the repository:

```sh
bundle install            # install development dependencies
bundle exec rspec         # run the tests
bundle exec rubocop       # run the linter
bundle exec rake install  # build and install the gem locally
```

The BS month-length table is in [`lib/englishnepalidateconverter/bs_calendar.rb`](lib/englishnepalidateconverter/bs_calendar.rb). To support more years, add rows there. The supported AD and BS ranges are derived from the table, and all conversion logic lives in [`lib/englishnepalidateconverter/converter.rb`](lib/englishnepalidateconverter/converter.rb).

## Contributing

Bug reports and pull requests are welcome on [GitHub](https://github.com/dlamichhane/englishnepalidateconverter).

1. Fork the repository and create a branch for your change.
2. Add tests for it in `spec/`.
3. Make sure `bundle exec rspec` and `bundle exec rubocop` pass.
4. Open a pull request.

## License

This gem is available under the [MIT License](LICENSE.txt).

Copyright (c) 2027 dlamichhane
