# frozen_string_literal: true

require "test_helper"

class UI::ItemTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_a_row_with_defaults
    render_inline(UI::Item.new) { "Row" }
    node = page.find("[data-slot='item']")
    assert_equal "div", node.tag_name
    assert_equal "Row", node.text
    assert_equal "default", node["data-variant"]
    assert_equal "default", node["data-size"]
    assert_includes node[:class].split, "gap-4"
    assert_includes node[:class].split, "p-4"
  end

  def test_variants
    render_inline(UI::Item.new(variant: :outline)) { "x" }
    assert_includes page.find("[data-slot='item']")[:class].split, "border-border"
  end

  def test_sizes
    render_inline(UI::Item.new(size: :sm)) { "x" }
    classes = page.find("[data-slot='item']")[:class].split
    assert_includes classes, "py-3"
    assert_equal "sm", page.find("[data-slot='item']")["data-size"]
  end

  def test_unknown_variant_and_size_fall_back_to_the_defaults
    render_inline(UI::Item.new(variant: :neon, size: :huge)) { "x" }
    node = page.find("[data-slot='item']")
    assert_equal "default", node["data-variant"]
    assert_equal "default", node["data-size"]
  end

  def test_a_plain_row_is_not_interactive
    render_inline(UI::Item.new) { "x" }
    classes = page.find("[data-slot='item']")[:class].split
    refute_includes classes, "cursor-pointer"
    refute_includes classes, "focus:ring-2"
  end

  def test_href_makes_a_link_with_hover_and_the_focus_ring
    render_inline(UI::Item.new(href: "/dashboard")) { "Overview" }
    node = page.find("a[data-slot='item']")
    assert_equal "/dashboard", node[:href]
    assert_includes node[:class].split, "hover:bg-accent/50"
    assert_includes node[:class].split, "focus:ring-2"
  end

  def test_button_tag_is_a_real_button
    render_inline(UI::Item.new(tag: :button)) { "x" }
    node = page.find("button[data-slot='item']")
    assert_equal "button", node[:type]
    assert_includes node[:class].split, "cursor-pointer"
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::Item.new(id: "i1", class: "p-2", data: { id: "7" })) { "x" }
    node = page.find("#i1")
    assert_includes node[:class].split, "p-2"
    refute_includes node[:class].split, "p-4"
    assert_equal "7", node["data-id"]
    assert_equal "item", node["data-slot"]
  end

  def test_only_a_safe_address_makes_a_link
    render_inline(UI::Item.new(href: "javascript:void(0)")) { "x" }
    assert_no_selector "a"
    assert_equal "div", page.find("[data-slot='item']").tag_name
    refute_includes page.find("[data-slot='item']")[:class].split, "focus:ring-2"
    [ "https://example.org", "mailto:camp@example.org", "/events", "#dates" ].each do |href|
      render_inline(UI::Item.new(href: href)) { "x" }
      assert_equal href, page.find("a[data-slot='item']")[:href]
    end
  end

  def test_false_is_not_an_address
    render_inline(UI::Item.new(href: false)) { "x" }
    assert_selector "div[data-slot='item']:not([href])"
  end

  def test_only_the_href_argument_gives_the_address
    render_inline(UI::Item.new(href: "/events", "href" => "/other")) { "x" }
    assert_equal 1, rendered_content.scan("href=").size
    assert_equal "/events", page.find("a[data-slot='item']")[:href]
    render_inline(UI::Item.new(tag: :a, "href" => "/other")) { "x" }
    assert_selector "a[data-slot='item']:not([href])"
  end
end
