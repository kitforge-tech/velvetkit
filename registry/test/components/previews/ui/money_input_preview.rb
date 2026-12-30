# frozen_string_literal: true

class UI::MoneyInputPreview < ViewComponent::Preview
  # @label Playground
  # @param unit text
  # @param value text { maxlength: 30 }
  # @param precision number { min: 0, max: 6 } "Decimals: 2 for paise or cents, 0 for whole amounts"
  # @param grouping select { choices: ["", thousands, indian] } "Blank: Indian for ₹, thousands otherwise. Try ₹ as the unit"
  # @param decimal_comma toggle "A comma for the decimals: 1.234,56"
  # @param negative toggle
  # @param size select { choices: [sm, default, lg] }
  # @param label text
  # @param hint text
  # @param disabled toggle
  # @param error text
  def playground(unit: "$", value: "123456.5", precision: 2, grouping: "", decimal_comma: false, negative: false, size: :default,
                 label: "Amount", hint: "", disabled: false, error: "")
    render(UI::MoneyInput.new(name: "amount", unit: unit, value: value.to_s.first(30).presence, precision: (precision.presence || 2).to_i.clamp(0, 6),
                              grouping: grouping.presence, negative: negative, size: size.to_sym,
                              separator: ("," if decimal_comma), delimiter: ("." if decimal_comma),
                              label: label.presence, hint: hint.presence, disabled: disabled,
                              error: error.presence, class: "max-w-xs"))
  end

  # @label Currencies
  def currencies; render_with_template; end

  # @label Sizes and States
  def sizes_and_states; render_with_template; end

  # @label Invoice Total, Following Live
  def invoice; render_with_template; end

  # @label Cash and Change at a Till
  def cash_tendered; render_with_template; end
end
