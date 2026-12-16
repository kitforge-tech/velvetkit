# frozen_string_literal: true

require "test_helper"

class UI::Marker::ContentTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_text_that_truncates
    render_inline(UI::Marker::Content.new) { "Explored 4 files" }
    node = page.find("[data-slot='marker-content']")
    assert_equal "Explored 4 files", node.text
    assert_includes node[:class].split, "truncate"
    refute_includes node[:class].split, "text-transparent"
  end

  def test_shimmer_turns_on_the_moving_gradient_with_a_reduced_motion_fallback
    render_inline(UI::Marker::Content.new(shimmer: true)) { "Compacting conversation" }
    classes = page.find("[data-slot='marker-content']")[:class]
    assert_includes classes, "velvetkit-shimmer"
    assert_includes classes, "motion-reduce:animate-none"
  end
end
