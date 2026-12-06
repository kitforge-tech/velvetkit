# frozen_string_literal: true

require "test_helper"

class UI::OtpInputTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_otp(**opts) = render_inline(UI::OtpInput.new(name: "code", **opts))

  def test_renders_one_input_and_a_box_for_each_character
    render_otp
    assert_selector "[data-slot='otp-input'][data-controller='ui--otp-input']"
    assert_selector "input[name='code'][data-ui--otp-input-target='input']", count: 1
    assert_selector "[data-slot='otp-slot']", count: 6
  end

  def test_length_sets_the_boxes_and_the_limit
    render_otp(length: 4)
    assert_selector "[data-slot='otp-slot']", count: 4
    assert_selector "input[maxlength='4']"
    assert_selector "[data-ui--otp-input-length-value='4']"
  end

  def test_input_asks_for_a_one_time_code
    render_otp
    assert_selector "input[autocomplete='one-time-code'][inputmode='numeric'][pattern='[0-9]*'][spellcheck='false']"
  end

  def test_alphanumeric_type
    render_otp(type: :alphanumeric)
    assert_selector "input[inputmode='text'][pattern='[A-Za-z0-9]*']"
    assert_selector "[data-ui--otp-input-type-value='alphanumeric']"
  end

  def test_an_unknown_type_is_numeric
    render_otp(type: :emoji)
    assert_selector "input[inputmode='numeric']"
  end

  def test_groups_add_separators
    render_otp(groups: [ 3, 3 ])
    assert_selector "[data-slot='otp-separator']", count: 1
    assert_selector "[data-slot='otp-slot']", count: 6
  end

  def test_groups_that_do_not_add_up_are_ignored
    render_otp(length: 6, groups: [ 2, 2 ])
    assert_no_selector "[data-slot='otp-separator']"
  end

  def test_boxes_are_hidden_from_screen_readers
    render_otp
    assert_selector "[aria-hidden='true'] [data-slot='otp-slot']", count: 6
  end

  def test_unlabelled_input_gets_an_aria_label
    render_otp
    assert_selector "input[aria-label='Verification code']"
  end

  def test_label_points_at_the_input_and_replaces_the_aria_label
    render_otp(label: "Code", id: "otp")
    assert_selector "label[for='otp']", text: "Code"
    assert_selector "input#otp:not([aria-label])"
  end

  def test_value_passes_through
    render_otp(value: "123")
    assert_selector "input[value='123']"
  end

  def test_submit_value
    render_otp(submit: true)
    assert_selector "[data-ui--otp-input-submit-value='true']"
  end

  def test_disabled
    render_otp(disabled: true)
    assert_selector "input[disabled]"
  end

  def test_error_marks_the_input_and_boxes
    render_otp(error: "Wrong code", id: "otp")
    assert_selector "input[aria-invalid='true'][aria-describedby='otp-error']"
    assert_selector "[data-slot='otp-slot'].border-destructive", count: 6
    assert_text "Wrong code"
  end

  def test_hint_describes_the_input
    render_otp(hint: "Sent by SMS", id: "otp")
    assert_selector "input[aria-describedby='otp-hint']"
  end

  def test_sizes
    render_otp(size: :lg)
    assert_selector "[data-slot='otp-slot'].h-12.w-12", count: 6
  end

  def test_class_and_attribute_passthrough
    render_otp(class: "mx-auto", data: { action: "ui--otp-input:complete->x#go" })
    assert_selector "[data-slot='otp-input'].mx-auto"
    assert_selector "input[data-action*='ui--otp-input:complete->x#go'][data-action*='input->ui--otp-input#sync']"
  end

  def test_input_is_invisible_but_covers_the_boxes
    render_otp
    assert_selector "input.absolute.inset-0.opacity-0"
  end
end
