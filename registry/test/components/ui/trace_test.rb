# frozen_string_literal: true

require "test_helper"

class UI::TraceTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_column_of_rows_with_no_role_of_its_own
    render_inline(UI::Trace.new) { "Rows" }
    node = page.find("[data-slot='trace']")
    assert_equal "Rows", node.text
    assert_includes node[:class].split, "flex-col"
    assert_nil node[:role]
  end

  def test_styles_a_link_that_wraps_a_line
    render_inline(UI::Trace.new) { "x" }
    classes = page.find("[data-slot='trace']")[:class].split
    assert_includes classes, "[&>a]:focus:ring-2"
    assert_includes classes, "[&>a:hover_[data-slot=trace-line]]:text-foreground"
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Trace.new(id: "t1", class: "gap-3", data: { turbo_permanent: true })) { "x" }
    node = page.find("#t1")
    assert_includes node[:class].split, "gap-3"
    refute_includes node[:class].split, "gap-1.5"
    assert_equal "true", node["data-turbo-permanent"]
  end
end
