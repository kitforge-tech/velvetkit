# frozen_string_literal: true

require "test_helper"

class UI::Bubble::ContentTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_div_by_default
    render_inline(UI::Bubble::Content.new) { "Hello" }
    node = page.find("[data-slot='bubble-content']")
    assert_equal "div", node.tag_name
    assert_equal "Hello", node.text
  end

  def test_colours_come_from_the_bubble_variant
    render_inline(UI::Bubble::Content.new) { "x" }
    classes = page.find("[data-slot='bubble-content']")[:class].split
    assert_includes classes, "group-data-[variant=muted]/bubble:bg-muted"
    assert_includes classes, "group-data-[variant=destructive]/bubble:text-foreground"
    assert_includes classes, "rounded-2xl"
  end

  def test_a_div_has_no_focus_ring
    render_inline(UI::Bubble::Content.new) { "x" }
    classes = page.find("[data-slot='bubble-content']")[:class].split
    refute_includes classes, "focus:ring-2"
    refute_includes classes, "cursor-pointer"
  end

  def test_button_tag_is_a_real_button_with_the_focus_ring
    render_inline(UI::Bubble::Content.new(tag: :button)) { "Click here" }
    node = page.find("button[data-slot='bubble-content']")
    assert_equal "button", node[:type]
    assert_includes node[:class].split, "focus:ring-2"
    assert_includes node[:class].split, "cursor-pointer"
  end

  def test_href_makes_a_link
    render_inline(UI::Bubble::Content.new(href: "/events/1")) { "Spring Camp" }
    node = page.find("a[data-slot='bubble-content']")
    assert_equal "/events/1", node[:href]
    assert_includes node[:class].split, "focus:ring-2"
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Bubble::Content.new(class: "px-6", aria: { label: "Reply" })) { "x" }
    node = page.find("[data-slot='bubble-content']")
    assert_includes node[:class].split, "px-6"
    refute_includes node[:class].split, "px-3.5"
    assert_equal "Reply", node["aria-label"]
  end

  def test_only_a_safe_address_makes_a_link
    render_inline(UI::Bubble::Content.new(href: "javascript:void(0)")) { "x" }
    assert_no_selector "a"
    assert_equal "div", page.find("[data-slot='bubble-content']").tag_name
    refute_includes page.find("[data-slot='bubble-content']")[:class].split, "focus:ring-2"
    [ "https://example.org", "mailto:camp@example.org", "/events", "#dates" ].each do |href|
      render_inline(UI::Bubble::Content.new(href: href)) { "x" }
      assert_equal href, page.find("a[data-slot='bubble-content']")[:href]
    end
  end

  def test_a_long_word_wraps
    render_inline(UI::Bubble::Content.new) { "x" }
    classes = page.find("[data-slot='bubble-content']")[:class].split
    assert_includes classes, "[overflow-wrap:anywhere]"
    # It sets the same property, and would win.
    refute_includes classes, "break-words"
  end

  def test_false_is_not_an_address
    render_inline(UI::Bubble::Content.new(href: false)) { "x" }
    assert_selector "div[data-slot='bubble-content']:not([href])"
  end

  def test_only_the_href_argument_gives_the_address
    render_inline(UI::Bubble::Content.new(href: "/events", "href" => "/other")) { "x" }
    assert_equal 1, rendered_content.scan("href=").size
    assert_equal "/events", page.find("a[data-slot='bubble-content']")[:href]
    render_inline(UI::Bubble::Content.new(tag: :a, "href" => "/other")) { "x" }
    assert_selector "a[data-slot='bubble-content']:not([href])"
  end
end
