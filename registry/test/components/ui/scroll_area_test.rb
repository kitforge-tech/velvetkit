# frozen_string_literal: true

require "test_helper"

class UI::ScrollAreaTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_area(**opts) = render_inline(UI::ScrollArea.new(**opts)) { "Long content" }

  def area = page.find("[data-slot='scroll-area']")

  def test_renders_its_content
    render_area
    assert_selector "[data-slot='scroll-area']", text: "Long content"
  end

  def test_scrolls_vertically_by_default
    render_area
    assert_includes area[:class], "overflow-y-auto"
    assert_includes area[:class], "overflow-x-hidden"
    assert_equal "vertical", area["data-orientation"]
  end

  def test_horizontal
    render_area(orientation: :horizontal)
    assert_includes area[:class], "overflow-x-auto"
    assert_includes area[:class], "overflow-y-hidden"
  end

  def test_both
    render_area(orientation: :both)
    assert_includes area[:class], "overflow-auto"
    refute_includes area[:class], "overflow-x-hidden"
  end

  def test_an_unknown_orientation_or_scrollbar_falls_back
    render_area(orientation: :diagonal, scrollbar: :neon)
    assert_equal "vertical", area["data-orientation"]
    assert_equal "auto", area["data-scrollbar"]
  end

  def test_slim_scrollbar_in_the_kit_colours_by_default
    render_area
    assert_includes area[:class], "[scrollbar-width:thin]"
    assert_includes area[:class], "[scrollbar-color:var(--thumb)_transparent]"
    assert_includes area[:class], "color-mix(in_oklab,var(--muted-foreground)_35%,transparent)"
  end

  def test_hover_scrollbar_shows_on_hover_and_focus_only
    render_area(scrollbar: :hover)
    assert_includes area[:class], "[--thumb:transparent]"
    assert_includes area[:class], "hover:[--thumb:"
    assert_includes area[:class], "focus-within:[--thumb:"
  end

  def test_hidden_scrollbar
    render_area(scrollbar: :hidden)
    assert_includes area[:class], "[scrollbar-width:none]"
    assert_includes area[:class], "[&::-webkit-scrollbar]:hidden"
    refute_includes area[:class], "[scrollbar-color"
  end

  def test_is_a_named_focusable_region
    render_area
    assert_selector "[data-slot='scroll-area'][role='region'][tabindex='0'][aria-label='Scrollable content']"
  end

  def test_label_names_the_region
    render_area(label: "Photos")
    assert_selector "[role='region'][aria-label='Photos']"
  end

  def test_not_focusable_has_no_tabindex_or_role
    render_area(focusable: false)
    assert_no_selector "[data-slot='scroll-area'][tabindex]"
    assert_no_selector "[data-slot='scroll-area'][role]"
    assert_no_selector "[data-slot='scroll-area'][aria-label]"
  end

  def test_not_focusable_can_still_be_named
    render_area(focusable: false, label: "Results")
    assert_selector "[data-slot='scroll-area'][aria-label='Results']:not([role])"
  end

  def test_has_the_kit_focus_ring
    render_area
    assert_includes area[:class], "focus:ring-2"
  end

  def test_class_sets_the_size_and_passes_through
    render_area(class: "h-72 w-64 rounded-md border", id: "list", data: { test: "x" })
    assert_selector "#list.h-72.w-64.border[data-test='x'][data-slot='scroll-area']"
    refute_includes area[:class], "rounded-sm"
  end
end
