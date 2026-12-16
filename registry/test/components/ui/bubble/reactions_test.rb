# frozen_string_literal: true

require "test_helper"

class UI::Bubble::ReactionsTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_defaults_to_the_bottom_end_edge
    render_inline(UI::Bubble::Reactions.new) { "👍" }
    node = page.find("[data-slot='bubble-reactions']")
    classes = node[:class].split
    assert_equal "👍", node.text
    assert_includes classes, "bottom-0"
    assert_includes classes, "translate-y-1/2"
    assert_includes classes, "end-2"
    assert_equal "bottom", node["data-side"]
  end

  def test_top_start
    render_inline(UI::Bubble::Reactions.new(side: :top, align: :start)) { "x" }
    classes = page.find("[data-slot='bubble-reactions']")[:class].split
    assert_includes classes, "top-0"
    assert_includes classes, "-translate-y-1/2"
    assert_includes classes, "start-2"
    refute_includes classes, "bottom-0"
  end

  def test_label_makes_the_row_one_image
    render_inline(UI::Bubble::Reactions.new(label: "2 thumbs up")) { "👍 2" }
    node = page.find("[data-slot='bubble-reactions']")
    assert_equal "img", node[:role]
    assert_equal "2 thumbs up", node["aria-label"]
  end

  def test_no_role_without_a_label
    render_inline(UI::Bubble::Reactions.new) { "x" }
    assert_nil page.find("[data-slot='bubble-reactions']")[:role]
  end

  def test_class_passthrough
    render_inline(UI::Bubble::Reactions.new(class: "gap-2")) { "x" }
    classes = page.find("[data-slot='bubble-reactions']")[:class].split
    assert_includes classes, "gap-2"
    refute_includes classes, "gap-1"
  end
end
