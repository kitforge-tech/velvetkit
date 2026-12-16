# frozen_string_literal: true

require "test_helper"

class UI::Attachment::PartsTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_media_variants
    render_inline(UI::Attachment::Media.new) { "x" }
    node = page.find("[data-slot='attachment-media']")
    assert_equal "icon", node["data-variant"]
    assert_includes node[:class].split, "bg-muted"
    render_inline(UI::Attachment::Media.new(variant: :image)) { "x" }
    node = page.find("[data-slot='attachment-media']")
    assert_equal "image", node["data-variant"]
    assert_includes node[:class].split, "overflow-hidden"
    render_inline(UI::Attachment::Media.new(variant: :neon)) { "x" }
    assert_equal "icon", page.find("[data-slot='attachment-media']")["data-variant"]
  end

  def test_text_parts
    render_inline(UI::Attachment::Title.new) { "a.pdf" }
    title = page.find("[data-slot='attachment-title']")
    assert_equal "a.pdf", title.text
    assert_includes title[:class].split, "truncate"
    assert_includes title[:class], "group-data-[state=uploading]/attachment:animate-[velvetkit-shimmer_2s_linear_infinite]"
    assert_includes title[:class], "group-data-[state=processing]/attachment:motion-reduce:animate-none"
    render_inline(UI::Attachment::Description.new) { "PDF · 2.4 MB" }
    assert_equal "PDF · 2.4 MB", page.find("[data-slot='attachment-description']").text
  end

  def test_content_and_actions_slots
    render_inline(UI::Attachment::Content.new) { "x" }
    assert page.has_css?("[data-slot='attachment-content']")
    render_inline(UI::Attachment::Actions.new(class: "extra")) { "x" }
    assert_includes page.find("[data-slot='attachment-actions']")[:class].split, "extra"
  end

  def test_action_is_a_named_icon_button
    render_inline(UI::Attachment::Action.new(label: "Remove a.pdf"))
    button = page.find("button[data-slot='attachment-action']")
    assert_equal "Remove a.pdf", button["aria-label"]
    assert_equal "button", button[:type]
    assert button.has_css?("svg")
    assert_no_selector "[data-icon-missing]"
  end

  def test_action_takes_another_icon_a_block_and_attributes
    render_inline(UI::Attachment::Action.new(label: "Retry a.pdf", icon: "rotate-cw", data: { action: "x#y" }))
    assert_equal "x#y", page.find("button")["data-action"]
    assert_no_selector "[data-icon-missing]"
    render_inline(UI::Attachment::Action.new(label: "Cancel")) { "Cancel" }
    assert_equal "Cancel", page.find("button").text
    assert_not page.has_css?("button svg")
  end

  def test_group_is_a_named_scrolling_group
    render_inline(UI::Attachment::Group.new) { "x" }
    group = page.find("[data-slot='attachment-group']")
    assert_equal "group", group[:role]
    assert_equal "Attachments", group["aria-label"]
    assert_includes group[:class].split, "overflow-x-auto"
    render_inline(UI::Attachment::Group.new(label: "Files to send")) { "x" }
    assert_equal "Files to send", page.find("[data-slot='attachment-group']")["aria-label"]
  end
end
