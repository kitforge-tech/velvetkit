# frozen_string_literal: true

require "test_helper"

class UI::Trace::CollapsibleTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_row(**options)
    render_inline(UI::Trace::Collapsible.new(**options)) do |row|
      row.with_trigger { "Ran node --version" }
      "v24.18.0"
    end
  end

  def test_the_line_is_the_trigger_and_the_detail_follows
    render_row
    details = page.find("details[data-slot='trace-collapsible']", visible: :all)
    assert_equal "Ran node --version", details.find("summary", visible: :all).text(:all).strip
    assert_includes details.text(:all), "v24.18.0"
  end

  def test_is_closed_by_default_and_opens_with_open_true
    render_row
    assert_nil page.find("details", visible: :all)[:open]
    render_row(open: true)
    assert page.find("details", visible: :all)[:open]
  end

  def test_the_detail_is_in_the_page_while_closed
    render_row
    assert_includes page.find("details", visible: :all).text(:all), "v24.18.0"
  end

  def test_the_detail_is_muted_and_lines_up_under_the_title
    render_row
    detail = page.find("details > div", visible: :all)[:class].split
    assert_includes detail, "text-muted-foreground"
    assert_includes detail, "ps-6"
  end

  def test_the_trigger_is_unpadded_and_keeps_the_focus_ring
    render_row
    summary = page.find("summary", visible: :all)[:class].split
    assert_includes summary, "px-0"
    refute_includes summary, "px-3"
    assert_includes summary, "focus:ring-2"
  end

  def test_class_and_attribute_passthrough
    render_row(id: "r1", class: "mt-2")
    details = page.find("#r1", visible: :all)
    assert_includes details[:class].split, "mt-2"
    assert_equal "trace-collapsible", details["data-slot"]
  end

  def test_a_long_word_in_the_detail_wraps
    assert_includes UI::Trace::Collapsible::CONTENT.split, "[overflow-wrap:anywhere]"
  end
end
