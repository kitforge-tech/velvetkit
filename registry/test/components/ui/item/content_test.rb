# frozen_string_literal: true

require "test_helper"

class UI::Item::ContentTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_div_in_its_slot
    render_inline(UI::Item::Content.new) { "Text" }
    node = page.find("[data-slot='item-content']")
    assert_equal "div", node.tag_name
    assert_equal "Text", node.text
    assert_includes node[:class].split, "flex-1"
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Item::Content.new(id: "p1", class: "mt-2", data: { id: "7" })) { "x" }
    node = page.find("#p1")
    assert_includes node[:class].split, "mt-2"
    assert_equal "7", node["data-id"]
    assert_equal "item-content", node["data-slot"]
  end

  def test_long_words_wrap
    render_inline(UI::Item::Content.new) { "x" }
    assert_includes page.find("[data-slot='item-content']")[:class].split, "[overflow-wrap:anywhere]"
  end
end
