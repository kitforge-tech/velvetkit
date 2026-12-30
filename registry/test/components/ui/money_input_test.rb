# frozen_string_literal: true

require "test_helper"

class UI::MoneyInputTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_money(**opts) = render_inline(UI::MoneyInput.new(name: "amount", **opts))

  def field = page.find("input[data-ui--money-input-target='field']")
  def hidden = page.find("input[type='hidden'][data-ui--money-input-target='value']", visible: :all)

  def test_shows_the_amount_grouped_and_posts_it_plain
    render_money(value: 1_234_567.5, unit: "$")
    assert_equal "1,234,567.50", field.value
    assert_equal "1234567.50", hidden.value
    assert_equal "amount", hidden[:name]
    assert_nil field[:name]
  end

  def test_rupees_group_the_indian_way
    render_money(value: 12_345_678.9, unit: "₹")
    assert_equal "1,23,45,678.90", field.value
    assert_equal "12345678.90", hidden.value
  end

  def test_grouping_can_be_chosen
    render_money(value: 1_234_567, unit: "₹", grouping: :thousands)
    assert_equal "1,234,567.00", field.value
    render_money(value: 1_234_567, unit: "$", grouping: :indian)
    assert_equal "12,34,567.00", field.value
  end

  def test_small_amounts_are_not_grouped
    render_money(value: 999, unit: "₹")
    assert_equal "999.00", field.value
  end

  def test_a_typed_string_is_read_with_the_delimiters_in_it
    render_money(value: "1,23,456.789", unit: "₹")
    assert_equal "1,23,456.79", field.value
    assert_equal "123456.79", hidden.value
  end

  def test_large_amounts_keep_every_digit
    render_money(value: "123456789012345.67", unit: "$")
    assert_equal "123456789012345.67", hidden.value
  end

  def test_an_amount_with_too_many_digits_leaves_the_field_empty
    [ "1e31", "-1e31", BigDecimal("1e31"), 10**31, "1e30", "9" * 31 ].each do |value|
      [ 0, 2 ].each do |precision|
        render_money(value: value, precision: precision, negative: true)
        assert_equal "", field.value.to_s
        assert_equal "", hidden.value.to_s
      end
    end
  end

  def test_thirty_digits_are_shown_in_full
    render_money(value: "9" * 30, precision: 0)
    assert_equal ([ "999" ] * 10).join(","), field.value
    assert_equal "9" * 30, hidden.value
    render_money(value: "1e29", unit: "₹")
    assert_equal "1#{'0' * 29}.00", hidden.value
  end

  def test_an_amount_that_rounds_up_past_thirty_digits_leaves_the_field_empty
    render_money(value: "#{'9' * 30}.999")
    assert_equal "", field.value.to_s
    assert_equal "", hidden.value.to_s
    render_money(value: "#{'9' * 30}.99")
    assert_equal "#{'9' * 30}.99", hidden.value
  end

  def test_the_controller_gets_its_limit_from_the_component
    render_money
    assert_equal UI::MoneyInput::MAX_DIGITS.to_s, root["data-ui--money-input-max-digits-value"]
  end

  def test_an_amount_too_small_to_see_is_zero
    [ "1e-32", "-1e-32", BigDecimal("1e-32") ].each do |value|
      render_money(value: value)
      assert_equal "0.00", field.value
      assert_equal "0.00", hidden.value
    end
  end

  def test_a_value_that_is_not_a_number_leaves_the_field_empty
    values = [ "NaN", "Infinity", "-Infinity" ].flat_map { |text| [ text, BigDecimal(text) ] }
    [ *values, Float::NAN, Float::INFINITY, "abc" ].each do |value|
      [ 0, 2 ].each do |precision|
        render_money(value: value, precision: precision)
        assert_equal "", field.value.to_s
        assert_equal "", hidden.value.to_s
      end
    end
  end

  def test_groups_every_length_of_amount
    { "1" => %w[1 1], "12" => %w[12 12], "123" => %w[123 123], "1234" => %w[1,234 1,234],
      "12345" => %w[12,345 12,345], "123456" => %w[123,456 1,23,456], "1234567" => %w[1,234,567 12,34,567],
      "12345678" => %w[12,345,678 1,23,45,678] }.each do |value, (thousands, indian)|
      render_money(value: value, precision: 0, grouping: :thousands)
      assert_equal thousands, field.value
      render_money(value: value, precision: 0, grouping: :indian)
      assert_equal indian, field.value
    end
  end

  def test_a_delimiter_of_more_than_one_character
    render_money(value: 1_234_567, delimiter: "&nbsp;", precision: 0)
    assert_equal "1&nbsp;234&nbsp;567", field.value
  end

  def test_no_value_is_empty_with_a_zero_placeholder
    render_money(unit: "₹")
    assert_equal "", field.value.to_s
    assert_equal "0.00", field[:placeholder]
    assert_equal "", hidden.value.to_s
  end

  def test_precision_zero_is_whole_amounts
    render_money(value: 1500.6, unit: "¥", precision: 0)
    assert_equal "1,501", field.value
    assert_equal "1501", hidden.value
    assert_equal "0", field[:placeholder]
  end

  def test_locale_separators
    render_money(value: 1234.5, unit: "€", separator: ",", delimiter: ".")
    assert_equal "1.234,50", field.value
    assert_equal "1234.50", hidden.value
    assert_equal ",", root["data-ui--money-input-separator-value"]
    assert_equal ".", root["data-ui--money-input-delimiter-value"]
  end

  def test_negative_amounts_only_when_allowed
    render_money(value: -250)
    assert_equal "250.00", field.value
    render_money(value: -250, negative: true)
    assert_equal "-250.00", field.value
    assert_equal "-250.00", hidden.value
  end

  def test_sign_sits_where_the_locale_writes_it
    render_money(unit: "₹")
    assert_selector "[data-align='inline-start']", text: "₹"
    I18n.with_locale(:en) do
      I18n.backend.store_translations(:en, number: { currency: { format: { format: "%n %u" } } })
      render_money(unit: "kr")
      assert_selector "[data-align='inline-end']", text: "kr"
    ensure
      I18n.backend.store_translations(:en, number: { currency: { format: { format: "%u%n" } } })
    end
  end

  def test_the_field_is_a_decimal_text_field_wired_to_the_controller
    render_money
    assert_selector "[data-slot='money-input'][data-controller='ui--money-input']"
    assert_equal "text", field[:type]
    assert_equal "decimal", field[:inputmode]
    assert_equal "off", field[:autocomplete]
    assert_equal "beforeinput->ui--money-input#guard keydown->ui--money-input#nudge input->ui--money-input#type " \
                 "blur->ui--money-input#finish", field["data-action"]
    assert_equal "1", root["data-ui--money-input-step-value"]
  end

  def test_step_is_written_plainly_for_the_arrow_keys
    render_money(step: 0.5)
    assert_equal "0.5", root["data-ui--money-input-step-value"]
    render_money(step: 100)
    assert_equal "100", root["data-ui--money-input-step-value"]
  end

  def test_a_step_out_of_range_is_one_whole_unit
    [ "1e31", "1e-32", BigDecimal("1e31"), Float::NAN, Float::INFINITY ].each do |step|
      render_money(step: step)
      assert_equal "1", root["data-ui--money-input-step-value"]
    end
  end

  def test_label_hint_and_error
    render_money(id: "amt", label: "Amount", hint: "Including GST", error: "Can't be blank", required: true)
    assert_selector "label[for='amt']", text: "Amount"
    assert_equal "amt-hint amt-error", field["aria-describedby"]
    assert_equal "true", field["aria-invalid"]
    assert field[:required]
  end

  def test_disabled_turns_off_both_fields
    render_money(value: 10, disabled: true)
    assert field[:disabled]
    assert hidden[:disabled]
  end

  def test_passes_attributes_to_the_field_and_class_to_the_root
    render_money(class: "max-w-xs", autofocus: true, data: { action: "change->cart#total" })
    assert_selector "[data-slot='money-input'].max-w-xs"
    assert field[:autofocus]
    assert_includes field["data-action"], "change->cart#total"
  end

  def root = page.find("[data-slot='money-input']")

  Invoice = Struct.new(:total) do
    def self.human_attribute_name(name, *) = name.to_s.humanize
    def to_model = self
    def model_name = ActiveModel::Name.new(self.class, nil, "Invoice")
    def persisted? = false
  end

  # A form object that keeps what was posted, as text or as a decimal.
  class Payment
    include ActiveModel::Model
    include ActiveModel::Attributes
    attribute :text, :string
    attribute :price, :decimal
    validates :text, :price, inclusion: { in: [] }
  end

  LOCALES = { point: { separator: ".", delimiter: "," }, comma: { separator: ",", delimiter: "." } }.freeze

  def test_a_failed_form_shows_the_amount_that_was_posted_each_time
    amounts = { 0 => %w[0 5 1234 -1234 1234567], 2 => %w[0.00 0.05 1.23 1234.56 -1234.56 1234567.80],
                3 => %w[0.000 1.234 -1.234 1234.567 1234567.890] }
    LOCALES.each_value do |locale|
      amounts.each do |precision, posts|
        posts.product(%i[text price]) do |posted, field|
          sent = posted
          2.times do
            payment = Payment.new(field => sent)
            refute payment.valid?
            form = ActionView::Helpers::FormBuilder.new(:payment, payment, vc_test_controller.view_context, {})
            render_inline(UI::MoneyInput.new(form: form, field: field, precision: precision, negative: true, **locale))
            sent = hidden.value
            assert_equal posted, sent, "#{field}, precision #{precision}, #{locale}"
          end
        end
      end
    end
  end

  def test_a_posted_amount_is_shown_the_way_the_locale_writes_it
    render_money(value: "1234.56", **LOCALES[:comma])
    assert_equal "1.234,56", self.field.value
    render_money(value: "-1234.56", negative: true, **LOCALES[:comma])
    assert_equal "-1.234,56", self.field.value
  end

  def test_every_amount_posts_all_its_decimals
    { 0 => %w[0 1234 -1235], 2 => %w[0.00 1234.00 -1234.50], 3 => %w[0.000 1234.000 -1234.500] }.each do |precision, posts|
      LOCALES.each_value do |locale|
        posted = [ 0, 1234, BigDecimal("-1234.5") ].map { |value| render_money(value: value, precision: precision, negative: true, **locale); hidden.value }
        assert_equal posts, posted, "precision #{precision}, #{locale}"
      end
    end
  end

  def test_other_text_is_read_the_way_the_locale_writes_it
    { "1.234,56" => "1234.56", "-1.234,56" => "-1234.56", "1.234" => "1234.00", "1.234.567" => "1234567.00",
      "1234,5" => "1234.50", "1234.56\n" => "123456.00" }.each do |text, posted|
      render_money(value: text, negative: true, **LOCALES[:comma])
      assert_equal posted, hidden.value, text.inspect
    end
    render_money(value: "1,234.56", **LOCALES[:point])
    assert_equal "1234.56", hidden.value
  end

  def test_the_number_of_decimals_decides_how_a_point_is_read
    { 0 => "1234", 2 => "1234.00", 3 => "1.234" }.each do |precision, posted|
      render_money(value: "1.234", precision: precision, **LOCALES[:comma])
      assert_equal posted, hidden.value, "precision #{precision}"
    end
  end

  def test_form_binding_names_the_hidden_field_reads_the_value_and_derives_the_label
    form = ActionView::Helpers::FormBuilder.new(:invoice, Invoice.new(BigDecimal("4999.5")), vc_test_controller.view_context, {})
    render_inline(UI::MoneyInput.new(form: form, field: :total, unit: "₹"))
    assert_equal "invoice[total]", hidden[:name]
    assert_equal "4999.50", hidden.value
    assert_equal "4,999.50", field.value
    assert_selector "label[for='#{field[:id]}']", text: "Total"
  end
end
