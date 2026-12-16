# frozen_string_literal: true

require "test_helper"

class UI::Item::DescriptionTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_p_in_its_slot
    render_inline(UI::Item::Description.new) { "Text" }
    node = page.find("[data-slot='item-description']")
    assert_equal "p", node.tag_name
    assert_equal "Text", node.text
    assert_includes node[:class].split, "line-clamp-2"
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Item::Description.new(id: "p1", class: "mt-2", data: { id: "7" })) { "x" }
    node = page.find("#p1")
    assert_includes node[:class].split, "mt-2"
    assert_equal "7", node["data-id"]
    assert_equal "item-description", node["data-slot"]
  end
end
