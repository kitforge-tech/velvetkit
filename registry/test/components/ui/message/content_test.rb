# frozen_string_literal: true

require "test_helper"

class UI::Message::ContentTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_column
    render_inline(UI::Message::Content.new) { "Reply" }
    node = page.find("[data-slot='message-content']")
    assert_equal "Reply", node.text
    assert_includes node[:class].split, "flex-col"
    assert_includes node[:class].split, "flex-1"
  end

  def test_follows_the_message_alignment
    render_inline(UI::Message::Content.new) { "x" }
    classes = page.find("[data-slot='message-content']")[:class].split
    assert_includes classes, "group-data-[align=end]/message:items-end"
    assert_includes classes, "group-data-[align=end]/message:max-w-[85%]"
  end

  def test_footer_slot_comes_after_the_content
    render_inline(UI::Message::Content.new) do |content|
      content.with_footer { "10:42" }
      "Body"
    end
    node = page.find("[data-slot='message-content']")
    assert_equal "10:42", node.find("[data-slot='message-footer']").text
    assert node.text.index("Body") < node.text.index("10:42")
  end

  def test_no_footer_when_not_given
    render_inline(UI::Message::Content.new) { "x" }
    assert page.has_no_css?("[data-slot='message-footer']")
  end

  def test_class_passthrough
    render_inline(UI::Message::Content.new(class: "gap-2")) { "x" }
    classes = page.find("[data-slot='message-content']")[:class].split
    assert_includes classes, "gap-2"
    refute_includes classes, "gap-1"
  end

  def test_long_words_wrap_and_wide_content_stays_in_the_column
    render_inline(UI::Message::Content.new) { "x" }
    classes = page.find("[data-slot='message-content']")[:class].split
    assert_includes classes, "[overflow-wrap:anywhere]"
    # :where, so a child's own max-w-* class still counts.
    assert_includes classes, "[:where(&>*)]:max-w-full"
  end
end
