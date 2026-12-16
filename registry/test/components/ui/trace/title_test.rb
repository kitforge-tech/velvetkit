# frozen_string_literal: true

require "test_helper"

class UI::Trace::TitleTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_truncating_sentence
    render_inline(UI::Trace::Title.new) { "Edited trace.tsx" }
    node = page.find("[data-slot='trace-title']")
    assert_equal "Edited trace.tsx", node.text
    assert_includes node[:class].split, "truncate"
  end

  def test_shimmers_only_while_its_line_is_running
    render_inline(UI::Trace::Title.new) { "x" }
    classes = page.find("[data-slot='trace-title']")[:class].split
    assert_includes classes, "group-data-[status=running]/trace-line:animate-[velvetkit-shimmer_2s_linear_infinite]"
    assert_includes classes, "group-data-[status=running]/trace-line:text-transparent"
  end

  def test_the_shimmer_stops_for_reduced_motion_and_the_text_stays_readable
    render_inline(UI::Trace::Title.new) { "x" }
    classes = page.find("[data-slot='trace-title']")[:class].split
    assert_includes classes, "group-data-[status=running]/trace-line:motion-reduce:animate-none"
    assert_includes classes, "group-data-[status=running]/trace-line:motion-reduce:text-muted-foreground"
  end

  def test_class_passthrough
    render_inline(UI::Trace::Title.new(class: "font-medium")) { "x" }
    assert_includes page.find("[data-slot='trace-title']")[:class].split, "font-medium"
  end
end
