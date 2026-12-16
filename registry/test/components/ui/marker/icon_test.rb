# frozen_string_literal: true

require "test_helper"

class UI::Marker::IconTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_draws_a_named_icon_and_is_hidden_from_screen_readers
    render_inline(UI::Marker::Icon.new(name: "check"))
    node = page.find("[data-slot='marker-icon']")
    assert_equal "true", node["aria-hidden"]
    assert node.has_css?("svg")
    assert_no_selector "[data-icon-missing]"
  end

  def test_holds_anything_when_given_no_name
    render_inline(UI::Marker::Icon.new) { "<i id='x'></i>".html_safe }
    assert page.find("[data-slot='marker-icon']").has_css?("i#x")
  end
end
