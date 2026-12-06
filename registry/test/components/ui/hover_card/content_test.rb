# frozen_string_literal: true

require "test_helper"

class UI::HoverCard::ContentTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_content(**opts)
    render_inline(UI::HoverCard.new) do |c|
      c.with_trigger { "t" }
      c.with_content(**opts) { "Maya, designer" }
    end
  end

  def content = page.find("[data-slot='hover-card-content']", visible: :all)

  def test_is_hidden_until_the_controller_opens_it
    render_content
    assert content[:hidden]
  end

  def test_opens_below_and_centered_by_default
    render_content
    assert_equal "bottom", content["data-side"]
    assert_equal "center", content["data-align"]
  end

  def test_side_and_align
    render_content(side: :right, align: :start)
    assert_equal "right", content["data-side"]
    assert_equal "start", content["data-align"]
  end

  def test_is_styled_as_a_floating_surface
    render_content
    %w[z-50 w-64 rounded-md border bg-popover shadow-md].each { |c| assert_includes content[:class], c }
  end

  def test_class_overrides_width
    render_content(class: "w-96")
    assert_includes content[:class], "w-96"
    refute_includes content[:class], "w-64"
  end

  def test_is_not_announced_as_a_dialog_or_tooltip
    render_content
    assert_nil content[:role]
  end
end
