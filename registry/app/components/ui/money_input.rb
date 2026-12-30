# frozen_string_literal: true

require "bigdecimal"
require "securerandom"

# An amount of money, written the way people read it: grouped as it's typed,
# with the currency sign beside it and the paise or cents filled in when the
# field is left. The form gets the plain number.
#
#   <%= render(UI::MoneyInput.new(name: "amount", value: 123456.5, unit: "₹", label: "Amount")) %>
#   <%= render(UI::MoneyInput.new(form: f, field: :price)) %>
#
# The reader sees "1,23,456.50"; a hidden field posts "123456.50", so the
# controller never has to strip commas. It always posts as many decimals as
# `precision:`, also when Enter is pressed after typing "1,234.5". Typing anything but digits and one
# decimal point is ignored, a pasted "₹1,23,456.789" is cleaned up, and no
# more decimals than `precision:` can be typed. It's a text field with the
# decimal keypad on phones, not type="number", which can't show grouping.
#
# The sign, separator, delimiter, precision and the sign's side come from the
# app's locale (`number.currency.format`), so each can be left out. `unit: "₹"`
# groups the Indian way (1,23,45,678) unless `grouping: :thousands` says
# otherwise; `grouping: :indian` asks for it with any sign. `precision: 0` is
# for whole amounts. Amounts can't be negative unless `negative: true`.
#
# An amount has up to 30 digits before its decimal point. A `value:` with more,
# or one that isn't a number, leaves the field empty. In the browser, anything
# typed, pasted or dropped that would make the amount longer is refused whole:
# the field keeps the amount it had, and so do ↑ and ↓ at the limit.
#
# A `value:` given as a String can be what the field posted, so an app that
# shows a form again can give it straight back. Exactly the posted format, an
# optional minus, digits, a point and as many decimals as `precision:` (no point
# for `precision: 0`), is read as posted; any other text is read the locale's
# way. Where the comma is the decimal mark, "1234.56" is 1.234,56 and "1.234" is
# 1.234,00, but with `precision: 3` "1.234" is the posted format: 1,234. Give a
# number, not a String, to leave no doubt.
#
# ↑ and ↓ add or take away one whole unit, or `step:` (0.5, 100), and Shift
# ten of them. Each press fires `input` and `change`, as a number field does.
#
# It takes the same label, hint, error, size and form-builder options as
# UI::NumberInput. The visible field fires `input` and `change` as usual; read
# the amount from the hidden field (`[data-ui--money-input-target=value]`).
class UI::MoneyInput < UI::Base
  SIZES = {
    sm:      "h-8 [&>input]:h-full [&>input]:text-xs",
    default: "h-9",
    lg:      "h-12 [&>input]:h-full [&>input]:text-base"
  }.freeze

  GROUPINGS = %i[thousands indian].freeze

  # The most digits before the decimal point. An amount with more isn't shown.
  # The controller takes its limit from here too, so the two can't differ.
  MAX_DIGITS = 30

  def initialize(name: nil, value: nil, form: nil, field: nil, unit: nil, precision: nil, separator: nil,
                 delimiter: nil, grouping: nil, negative: false, step: 1, size: :default, label: nil, hint: nil,
                 error: nil, required: false, disabled: false, placeholder: nil, class: nil, **html_attrs)
    @name        = name
    @form        = form
    @field       = field
    @unit        = unit || currency(:unit, "$")
    @precision   = Integer(precision || currency(:precision, 2))
    @separator   = separator || currency(:separator, ".")
    @delimiter   = delimiter || currency(:delimiter, ",")
    @grouping    = GROUPINGS.include?(grouping&.to_sym) ? grouping.to_sym : (@unit == "₹" ? :indian : :thousands)
    @negative    = negative
    @step        = step
    @size        = SIZES.key?(size.to_sym) ? size.to_sym : :default
    @required    = required
    @disabled    = disabled
    @placeholder = placeholder
    @user_class  = binding.local_variable_get(:class)
    @html_attrs  = html_attrs
    @input_id    = html_attrs.delete(:id) || "ui-money-input-#{SecureRandom.hex(4)}"
    @amount      = amount(bound || value)
    @wrapper     = UI::FormField.new(label: label, hint: hint, error: error, required: required, disabled: disabled,
                                     form: form, field: field, for: @input_id)
  end

  attr_reader :wrapper

  def root_attrs
    { class: cn("w-full", @user_class),
      data: { slot: "money-input", controller: "ui--money-input", "ui--money-input-separator-value": @separator,
              "ui--money-input-delimiter-value": @delimiter, "ui--money-input-precision-value": @precision,
              "ui--money-input-max-digits-value": MAX_DIGITS,
              "ui--money-input-grouping-value": @grouping, "ui--money-input-negative-value": @negative,
              "ui--money-input-step-value": plain_step } }
  end

  def group_component
    UI::InputGroup.new(class: cn("[&>input]:tabular-nums", SIZES[@size]),
                       data: { disabled: (true if @disabled) }.compact)
  end

  def field_options
    data = @html_attrs[:data] || {}
    action = [ "beforeinput->ui--money-input#guard keydown->ui--money-input#nudge input->ui--money-input#type " \
             "blur->ui--money-input#finish", data[:action] ].compact.join(" ")
    { type: :text, inputmode: "decimal", autocomplete: "off", spellcheck: false, value: shown,
      placeholder: @placeholder || shown(BigDecimal(0)), required: @required, disabled: @disabled,
      error: wrapper.error?, "aria-describedby": wrapper.describedby, **@html_attrs, id: @input_id,
      data: data.merge("ui--money-input-target": "field", action: action) }.compact
  end

  def hidden_attrs
    { type: "hidden", name: hidden_name, value: plain, disabled: (true if @disabled),
      data: { "ui--money-input-target": "value" } }.compact
  end

  def unit = @unit

  # The sign goes where the locale writes it: "%u%n" before, "%n %u" after.
  def unit_align
    pattern = currency(:format, "%u%n")
    pattern.index("%u").to_i > pattern.index("%n").to_i ? "inline-end" : "inline-start"
  end

  # What the reader sees: "1,23,456.50".
  def shown(amount = @amount) = written(amount, @separator) { |whole| group(whole) }

  # What the form posts: "123456.50". Built from the digits, never a float.
  def plain = written(@amount, ".").to_s

  private

  def written(amount, separator)
    return nil if amount.nil?

    whole, fraction = amount.abs.to_s("F").split(".")
    text = block_given? ? yield(whole) : whole
    text += separator + fraction.to_s.ljust(@precision, "0")[0, @precision] if @precision.positive?
    amount.negative? ? "-#{text}" : text
  end

  def currency(key, default) = I18n.t("number.currency.format.#{key}", default: default)

  def hidden_name
    return "#{@form.object_name}[#{@field}]" if @form && @field

    @name
  end

  def bound
    return nil unless @form && @field && @form.object.respond_to?(@field)

    @form.object.public_send(@field)
  end

  def amount(value)
    return nil if value.blank?

    number = value.is_a?(Numeric) ? decimal(value) : decimal(point_decimal(value.to_s))
    return nil unless writable?(number)

    number = number.abs unless @negative
    # round(0) gives an Integer; keep a BigDecimal.
    rounded = BigDecimal(number.round(@precision))
    # Rounding up can add a digit.
    rounded if writable?(rounded)
  rescue ArgumentError
    nil
  end

  # Text with a point for its decimals and no delimiters.
  def point_decimal(text) = text.match?(posted_format) ? text : text.delete(@delimiter).tr(@separator, ".")

  # What `plain` writes.
  def posted_format = @precision.positive? ? /\A-?\d+\.\d{#{@precision}}\z/ : /\A-?\d+\z/

  # Kept as it is, without a change to text.
  def decimal(value)
    value.is_a?(BigDecimal) || value.is_a?(Integer) ? BigDecimal(value) : BigDecimal(value.to_s)
  end

  # Only a number that the field can show.
  def writable?(number) = number.finite? && number.exponent <= MAX_DIGITS

  # One whole unit for a step out of range.
  def plain_step
    step = decimal(@step)
    return "1" unless writable?(step) && step.exponent >= -MAX_DIGITS

    step.to_s("F").delete_suffix(".0")
  end

  # 1234567 -> 1,234,567, or the Indian way, 12,34,567: the last three
  # digits, then twos.
  def group(digits)
    return in_groups(digits, 3) unless @grouping == :indian
    return digits if digits.length <= 3

    "#{in_groups(digits[0...-3], 2)}#{@delimiter}#{digits[-3..]}"
  end

  # Counted from the right, so the first group is the short one.
  def in_groups(digits, size)
    first = digits.length % size
    [ digits[0, first], *digits[first..].scan(/.{#{size}}/) ].reject(&:empty?).join(@delimiter)
  end
end
