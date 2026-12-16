# frozen_string_literal: true

require "test_helper"

class UI::AttachmentTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_done_card_by_default
    render_inline(UI::Attachment.new) { "x" }
    node = page.find("[data-slot='attachment']")
    assert_equal "done", node["data-state"]
    assert_equal "default", node["data-size"]
    assert_includes node[:class].split, "group/attachment"
    assert_nil node[:role]
    assert_nil node["aria-live"]
  end

  def test_every_state_is_exposed_to_its_parts
    UI::Attachment::STATES.each do |state|
      render_inline(UI::Attachment.new(state: state)) { "x" }
      assert_equal state.to_s, page.find("[data-slot='attachment']")["data-state"]
    end
  end

  def test_an_error_has_a_destructive_border
    render_inline(UI::Attachment.new(state: :error)) { "x" }
    assert_includes page.find("[data-slot='attachment']")[:class].split, "border-destructive/50"
  end

  def test_sizes
    render_inline(UI::Attachment.new(size: :sm)) { "x" }
    node = page.find("[data-slot='attachment']")
    assert_equal "sm", node["data-size"]
    assert_includes node[:class].split, "p-1.5"
  end

  def test_unknown_state_and_size_fall_back
    render_inline(UI::Attachment.new(state: :weird, size: :huge)) { "x" }
    node = page.find("[data-slot='attachment']")
    assert_equal "done", node["data-state"]
    assert_equal "default", node["data-size"]
  end

  def test_class_and_attributes_pass_through
    render_inline(UI::Attachment.new(class: "max-w-xs", data: { id: "7" })) { "x" }
    node = page.find("[data-slot='attachment']")
    assert_includes node[:class].split, "max-w-xs"
    assert_equal "7", node["data-id"]
  end
end
