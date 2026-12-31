# frozen_string_literal: true

require "test_helper"

class UI::MessageScrollerTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_scroller(**opts)
    render_inline(UI::MessageScroller.new(**opts)) do |scroller|
      scroller.with_button
      vc_test_controller.view_context.render(UI::MessageScroller::Content.new) { "Hello" }
    end
  end

  def test_renders_a_scroll_box_with_the_controller
    render_scroller
    root = page.find("[data-slot='message-scroller']")
    assert_equal "ui--message-scroller", root["data-controller"]
    assert_includes root[:class].split, "relative"
    viewport = page.find("[data-slot='message-scroller-viewport']")
    assert_equal "0", viewport[:tabindex]
    assert_includes viewport[:class].split, "overflow-y-auto"
    assert_equal "ui--message-scroller#scrolled", viewport["data-action"][/scroll->(\S+)/, 1]
  end

  def test_the_messages_are_a_polite_log
    render_scroller
    log = page.find("[role='log']")
    assert_equal "polite", log["aria-live"]
    assert_equal "additions", log["aria-relevant"]
    assert_equal "Messages", log["aria-label"]
    assert_equal "Hello", log.text
  end

  def test_the_log_takes_aria_busy_and_a_label
    render_inline(UI::MessageScroller::Content.new(label: "Chat", aria: { busy: true })) { "x" }
    log = page.find("[role='log']")
    assert_equal "Chat", log["aria-label"]
    assert_equal "true", log["aria-busy"]
    assert_equal "polite", log["aria-live"]
  end

  def test_the_jump_button_starts_hidden_and_is_named
    render_scroller
    button = page.find("[data-slot='message-scroller-button']", visible: :all)
    assert button[:hidden]
    assert_equal "Jump to latest message", button["aria-label"]
    assert_equal "button", button[:type]
    assert_equal "ui--message-scroller#jump", button["data-action"][/click->(\S+)/, 1]
    assert button.has_css?("svg", visible: :all)
  end

  def test_class_passes_through_to_the_root
    render_scroller(class: "h-96")
    assert_includes page.find("[data-slot='message-scroller']")[:class].split, "h-96"
  end

  def test_the_frame_shows_a_ring_when_the_box_has_the_focus
    render_scroller
    classes = page.find("[data-slot='message-scroller']")[:class].split
    assert_includes classes, "has-[[data-slot=message-scroller-viewport]:focus]:ring-2"
    assert_includes classes, "has-[[data-slot=message-scroller-viewport]:focus]:ring-primary"
  end

  def test_long_words_wrap
    render_scroller
    assert_includes page.find("[role='log']")[:class].split, "[overflow-wrap:anywhere]"
  end
end
