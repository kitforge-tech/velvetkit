# frozen_string_literal: true

require "test_helper"

class UI::Bubble::GroupTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_stacks_its_bubbles_close_together
    render_inline(UI::Bubble::Group.new) do
      view = vc_test_controller.view_context
      view.render(UI::Bubble.new) { "One" } + view.render(UI::Bubble.new) { "Two" }
    end
    group = page.find("[data-slot='bubble-group']")
    assert_includes group[:class].split, "flex-col"
    assert_includes group[:class].split, "gap-0.5"
    assert_equal 2, group.all("[data-slot='bubble']").size
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Bubble::Group.new(id: "g1", class: "gap-2")) { "x" }
    group = page.find("#g1")
    assert_includes group[:class].split, "gap-2"
    refute_includes group[:class].split, "gap-0.5"
  end
end
