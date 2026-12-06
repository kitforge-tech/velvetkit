# frozen_string_literal: true

require "test_helper"

class UI::HoverCard::TriggerTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_trigger(**opts)
    render_inline(UI::HoverCard.new) do |c|
      c.with_trigger(**opts) { "<a href='/u/maya'>@maya</a>".html_safe }
      c.with_content { "c" }
    end
  end

  def test_wraps_the_link
    render_trigger
    assert_selector "span[data-ui--hover-card-target='trigger'] a[href='/u/maya']", text: "@maya"
  end

  def test_passes_class_and_attributes
    render_trigger(class: "font-medium", title: "Maya")
    assert_selector "span[data-ui--hover-card-target='trigger'].font-medium[title='Maya']"
  end

  def test_has_no_button_semantics
    render_trigger
    assert_no_selector "[data-ui--hover-card-target='trigger'][aria-haspopup]"
    assert_no_selector "[data-ui--hover-card-target='trigger'][role='button']"
  end
end
