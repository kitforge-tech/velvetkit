# frozen_string_literal: true

require "test_helper"

class UI::Trace::DescriptionTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_secondary_text_that_does_not_truncate
    render_inline(UI::Trace::Description.new) { "8 results" }
    node = page.find("[data-slot='trace-description']")
    assert_equal "8 results", node.text
    assert_includes node[:class].split, "shrink-0"
    refute_includes node[:class].split, "truncate"
  end

  def test_class_passthrough
    render_inline(UI::Trace::Description.new(class: "text-sm")) { "x" }
    classes = page.find("[data-slot='trace-description']")[:class].split
    assert_includes classes, "text-sm"
    refute_includes classes, "text-xs"
  end

  def test_a_long_description_wraps_in_half_of_the_line
    render_inline(UI::Trace::Description.new) { "x" }
    classes = page.find("[data-slot='trace-description']")[:class].split
    assert_includes classes, "max-w-1/2"
    assert_includes classes, "whitespace-normal"
    assert_includes classes, "[overflow-wrap:anywhere]"
    assert_includes classes, "text-muted-foreground"
  end
end
