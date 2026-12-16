# frozen_string_literal: true

require "test_helper"

class UI::Item::SeparatorTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_rule
    render_inline(UI::Item::Separator.new)
    node = page.find("hr[data-slot='item-separator']")
    assert_includes node[:class].split, "border-t"
    assert_includes node[:class].split, "w-full"
  end

  def test_class_passthrough
    render_inline(UI::Item::Separator.new(class: "my-2"))
    classes = page.find("[data-slot='item-separator']")[:class].split
    assert_includes classes, "my-2"
    refute_includes classes, "my-0"
  end
end
