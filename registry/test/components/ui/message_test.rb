# frozen_string_literal: true

require "test_helper"

class UI::MessageTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_defaults_to_the_start_of_the_row
    render_inline(UI::Message.new) { "x" }
    message = page.find("[data-slot='message']")
    assert_equal "start", message["data-align"]
    assert_includes message[:class].split, "flex-row"
    assert_includes message[:class].split, "group/message"
    assert_nil message["data-role"]
  end

  def test_end_alignment_reverses_the_row
    render_inline(UI::Message.new(align: :end)) { "x" }
    message = page.find("[data-slot='message']")
    assert_equal "end", message["data-align"]
    assert_includes message[:class].split, "flex-row-reverse"
    refute_includes message[:class].split, "flex-row"
  end

  def test_user_role_is_the_end_alignment
    render_inline(UI::Message.new(role: :user)) { "x" }
    message = page.find("[data-slot='message']")
    assert_equal "end", message["data-align"]
    assert_equal "user", message["data-role"]
  end

  def test_assistant_role_is_the_start_alignment
    render_inline(UI::Message.new(role: :assistant)) { "x" }
    message = page.find("[data-slot='message']")
    assert_equal "start", message["data-align"]
    assert_equal "assistant", message["data-role"]
  end

  def test_align_wins_over_role
    render_inline(UI::Message.new(role: :user, align: :start)) { "x" }
    assert_equal "start", page.find("[data-slot='message']")["data-align"]
  end

  def test_unknown_align_falls_back_to_start
    render_inline(UI::Message.new(align: :middle)) { "x" }
    assert_equal "start", page.find("[data-slot='message']")["data-align"]
  end

  def test_content_slot_holds_a_bubble
    render_inline(UI::Message.new(align: :end)) do |message|
      message.with_content { "Hello" }
    end
    assert_equal "Hello", page.find("[data-slot='message'] [data-slot='message-content']").text
  end

  def test_avatar_with_initials
    render_inline(UI::Message.new) do |message|
      message.with_avatar(fallback: "AI", alt: "Assistant")
      message.with_content { "x" }
    end
    avatar = page.find("[data-slot='message'] [data-slot='avatar']")
    assert_equal "AI", avatar.text.strip
    assert_equal "Assistant", avatar["aria-label"]
  end

  def test_avatar_with_image
    render_inline(UI::Message.new) do |message|
      message.with_avatar(src: "/me.png", alt: "Me")
    end
    assert_equal "Me", page.find("[data-slot='avatar'] img")[:alt]
  end

  def test_no_avatar_or_content_when_not_given
    render_inline(UI::Message.new) { "x" }
    assert page.has_no_css?("[data-slot='avatar']")
    assert page.has_no_css?("[data-slot='message-content']")
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Message.new(id: "m1", class: "gap-6", data: { turbo_permanent: true })) { "x" }
    message = page.find("#m1")
    assert_includes message[:class].split, "gap-6"
    refute_includes message[:class].split, "gap-3"
    assert_equal "true", message["data-turbo-permanent"]
    assert_equal "message", message["data-slot"]
  end
end
