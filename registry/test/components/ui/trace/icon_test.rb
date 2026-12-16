# frozen_string_literal: true

require "test_helper"

class UI::Trace::IconTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_is_hidden_from_assistive_tech
    render_inline(UI::Trace::Icon.new) { "x" }
    assert_equal "true", page.find("[data-slot='trace-icon']", visible: :all)["aria-hidden"]
  end

  def test_draws_an_icon_by_name
    render_inline(UI::Trace::Icon.new(name: "search"))
    assert page.has_css?("[data-slot='trace-icon'] svg[data-icon='search']", visible: :all)
  end

  def test_holds_anything_in_a_block
    render_inline(UI::Trace::Icon.new) { "dot" }
    assert_equal "dot", page.find("[data-slot='trace-icon']", visible: :all).text(:all)
  end

  def test_class_passthrough
    render_inline(UI::Trace::Icon.new(class: "size-5")) { "x" }
    classes = page.find("[data-slot='trace-icon']", visible: :all)[:class].split
    assert_includes classes, "size-5"
    refute_includes classes, "size-4"
  end
end
