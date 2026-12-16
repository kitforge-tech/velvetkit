# frozen_string_literal: true

require "test_helper"

class UI::PromptInput::SubmitTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_shows_both_the_arrow_and_the_stop_square_for_the_css_to_choose
    render_inline(UI::PromptInput::Submit.new)
    button = page.find("[data-slot='prompt-input-submit']")
    assert button.has_css?("svg")
    assert button.has_css?("span[aria-hidden='true']")
    assert_equal "ui--prompt-input#stop", button["data-action"][/click->(\S+)/, 1]
  end

  def test_the_arrow_icon_is_known
    render_inline(UI::PromptInput::Submit.new)
    assert_no_selector "[data-icon-missing]"
  end
end
