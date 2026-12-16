# frozen_string_literal: true

require "test_helper"

class UI::BubbleTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_bubble_with_defaults
    render_inline(UI::Bubble.new) { "x" }
    bubble = page.find("[data-slot='bubble']")
    assert_equal "default", bubble["data-variant"]
    assert_equal "start", bubble["data-align"]
    assert_includes bubble[:class].split, "group/bubble"
    assert_includes bubble[:class].split, "me-auto"
  end

  def test_every_variant_is_exposed_to_its_parts
    UI::Bubble::VARIANTS.each do |variant|
      render_inline(UI::Bubble.new(variant: variant)) { "x" }
      assert_equal variant.to_s, page.find("[data-slot='bubble']")["data-variant"]
    end
  end

  def test_unknown_variant_falls_back_to_default
    render_inline(UI::Bubble.new(variant: :neon)) { "x" }
    assert_equal "default", page.find("[data-slot='bubble']")["data-variant"]
  end

  def test_end_alignment_uses_a_logical_margin
    render_inline(UI::Bubble.new(align: :end)) { "x" }
    bubble = page.find("[data-slot='bubble']")
    assert_equal "end", bubble["data-align"]
    assert_includes bubble[:class].split, "ms-auto"
    refute_includes bubble[:class].split, "me-auto"
  end

  def test_content_and_reactions_slots
    render_inline(UI::Bubble.new) do |bubble|
      bubble.with_content { "Hello" }
      bubble.with_reactions { "👍" }
    end
    assert_equal "Hello", page.find("[data-slot='bubble'] [data-slot='bubble-content']").text
    assert_equal "👍", page.find("[data-slot='bubble'] [data-slot='bubble-reactions']").text
  end

  def test_parts_work_as_children
    render_inline(UI::Bubble.new) do
      vc_test_controller.view_context.render(UI::Bubble::Content.new) { "Child" }
    end
    assert_equal "Child", page.find("[data-slot='bubble'] [data-slot='bubble-content']").text
  end

  def test_no_content_or_reactions_when_not_given
    render_inline(UI::Bubble.new) { "x" }
    assert page.has_no_css?("[data-slot='bubble-content']")
    assert page.has_no_css?("[data-slot='bubble-reactions']")
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Bubble.new(id: "b1", class: "max-w-xs", data: { id: "7" })) { "x" }
    bubble = page.find("#b1")
    assert_includes bubble[:class].split, "max-w-xs"
    assert_equal "7", bubble["data-id"]
    assert_equal "bubble", bubble["data-slot"]
  end
end
