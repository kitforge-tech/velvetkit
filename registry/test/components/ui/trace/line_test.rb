# frozen_string_literal: true

require "test_helper"

class UI::Trace::LineTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_is_a_span_so_it_is_not_a_tab_stop
    render_inline(UI::Trace::Line.new) { "Searched" }
    node = page.find("[data-slot='trace-line']")
    assert_equal "span", node.tag_name
    assert_nil node[:tabindex]
    assert_includes node[:class].split, "group/trace-line"
  end

  def test_done_work_has_no_status
    render_inline(UI::Trace::Line.new) { "x" }
    assert_nil page.find("[data-slot='trace-line']")["data-status"]
  end

  def test_each_status_is_exposed_to_the_parts_inside
    %i[running error pending].each do |status|
      render_inline(UI::Trace::Line.new(status: status)) { "x" }
      assert_equal status.to_s, page.find("[data-slot='trace-line']")["data-status"]
    end
  end

  def test_error_is_destructive_and_pending_keeps_the_readable_muted_colour
    render_inline(UI::Trace::Line.new(status: :error)) { "x" }
    assert_includes page.find("[data-slot='trace-line']")[:class].split, "text-destructive"
    render_inline(UI::Trace::Line.new(status: :pending)) { "x" }
    assert_includes page.find("[data-slot='trace-line']")[:class].split, "text-muted-foreground"
    assert_no_selector "[class*='text-muted-foreground/']"
  end

  def test_unknown_status_is_done_work
    render_inline(UI::Trace::Line.new(status: :stuck)) { "x" }
    assert_nil page.find("[data-slot='trace-line']")["data-status"]
  end

  def test_class_passthrough
    render_inline(UI::Trace::Line.new(class: "gap-4")) { "x" }
    classes = page.find("[data-slot='trace-line']")[:class].split
    assert_includes classes, "gap-4"
    refute_includes classes, "gap-2"
  end
end
