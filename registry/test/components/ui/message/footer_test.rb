# frozen_string_literal: true

require "test_helper"

class UI::Message::FooterTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_row_for_actions
    render_inline(UI::Message::Footer.new) { "10:42" }
    node = page.find("[data-slot='message-footer']")
    assert_equal "10:42", node.text
    assert_includes node[:class].split, "flex"
    assert_includes node[:class].split, "text-muted-foreground"
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Message::Footer.new(id: "f1", class: "gap-3")) { "x" }
    node = page.find("#f1")
    assert_includes node[:class].split, "gap-3"
    refute_includes node[:class].split, "gap-1"
  end
end
