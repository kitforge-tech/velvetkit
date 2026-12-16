# frozen_string_literal: true

require "test_helper"

class UI::CodeBlock::CopyButtonTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_is_a_named_button_that_copies
    render_inline(UI::CodeBlock::CopyButton.new)
    button = page.find("button[data-slot='code-block-copy']")
    assert_equal "button", button[:type]
    assert_equal "Copy", button["aria-label"]
    assert_equal "ui--code-block#copy", button["data-action"][/click->(\S+)/, 1]
    assert_nil button["data-value"]
  end

  def test_value_overrides_the_text_that_is_copied
    render_inline(UI::CodeBlock::CopyButton.new(value: "pnpm dev"))
    assert_equal "pnpm dev", page.find("button")["data-value"]
  end

  def test_carries_the_result_words_and_a_live_region
    render_inline(UI::CodeBlock::CopyButton.new)
    button = page.find("button")
    assert_equal "Copied", button["data-copied-label"]
    assert_equal "Couldn't copy", button["data-failed-label"]
    status = page.find("[role='status']", visible: :all)
    assert_equal "status", status["data-ui--code-block-target"]
  end

  def test_has_the_three_icons_and_none_is_missing
    render_inline(UI::CodeBlock::CopyButton.new)
    assert_equal 3, page.all("button svg", visible: :all).size
    assert_no_selector "[data-icon-missing]", visible: :all
  end

  def test_label_and_disabled_pass_through
    render_inline(UI::CodeBlock::CopyButton.new(label: "Copy command", disabled: true))
    button = page.find("button", visible: :all)
    assert_equal "Copy command", button["aria-label"]
    assert button[:disabled]
  end
end
