# frozen_string_literal: true

require "test_helper"

class UI::Suggestion::ListTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_scrolls_sideways_by_default
    render_inline(UI::Suggestion::List.new) { "x" }
    list = page.find("[data-slot='suggestion-list']")
    assert_includes list[:class].split, "overflow-x-auto"
    assert_nil list[:tabindex]
    assert_equal "x", page.find("[data-slot='suggestion-list'] > div").text
  end

  def test_wrap_puts_the_suggestions_on_more_lines
    render_inline(UI::Suggestion::List.new(wrap: true, class: "mb-2")) { "x" }
    list = page.find("[data-slot='suggestion-list']")
    assert_includes list[:class].split, "flex-wrap"
    assert_includes list[:class].split, "mb-2"
    refute_includes list[:class].split, "overflow-x-auto"
  end

  def test_only_a_list_that_wraps_tells_its_suggestions
    render_inline(UI::Suggestion::List.new(wrap: true)) { "x" }
    list = page.find("[data-slot='suggestion-list']")
    assert_includes list[:class].split, "group/suggestion-list"
    assert_equal "true", list["data-wrap"]
    render_inline(UI::Suggestion::List.new) { "x" }
    assert_nil page.find("[data-slot='suggestion-list']")["data-wrap"]
  end

  def test_the_scrolling_row_has_room_for_the_focus_ring
    render_inline(UI::Suggestion::List.new) { "x" }
    assert_includes page.find("[data-slot='suggestion-list'] > div")[:class].split, "p-1"
  end
end
