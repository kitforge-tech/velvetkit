# frozen_string_literal: true

require "test_helper"

class UI::MarkerTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_an_inline_line_by_default
    render_inline(UI::Marker.new) { "Explored 4 files" }
    node = page.find("[data-slot='marker']")
    assert_equal "div", node.tag_name
    assert_equal "default", node["data-variant"]
    assert_nil node[:role]
    assert_includes node[:class].split, "text-muted-foreground"
  end

  def test_separator_draws_a_rule_each_side
    render_inline(UI::Marker.new(variant: :separator)) { "Today" }
    node = page.find("[data-slot='marker']")
    assert_equal "separator", node["data-variant"]
    assert_includes node[:class].split, "before:flex-1"
    assert_includes node[:class].split, "after:flex-1"
    assert_nil node[:role]
  end

  def test_unknown_variant_falls_back_to_default
    render_inline(UI::Marker.new(variant: :neon)) { "x" }
    assert_equal "default", page.find("[data-slot='marker']")["data-variant"]
  end

  def test_role_and_other_attributes_pass_through
    render_inline(UI::Marker.new(role: "status", class: "my-2", data: { id: "1" })) { "Compacting conversation" }
    node = page.find("[data-slot='marker']")
    assert_equal "status", node[:role]
    assert_equal "1", node["data-id"]
    assert_includes node[:class].split, "my-2"
  end

  def test_href_makes_a_link_with_the_focus_ring
    render_inline(UI::Marker.new(href: "/pr/1")) { "View the pull request" }
    node = page.find("a[data-slot='marker']")
    assert_equal "/pr/1", node[:href]
    assert_includes node[:class].split, "focus:ring-2"
  end

  def test_button_tag_is_a_button_that_does_not_submit
    render_inline(UI::Marker.new(tag: :button)) { "Undo" }
    node = page.find("button[data-slot='marker']")
    assert_equal "button", node[:type]
  end

  def test_a_plain_marker_is_not_interactive
    render_inline(UI::Marker.new) { "x" }
    refute_includes page.find("[data-slot='marker']")[:class].split, "focus:ring-2"
  end

  def test_only_a_safe_address_makes_a_link
    render_inline(UI::Marker.new(href: "javascript:void(0)")) { "x" }
    assert_no_selector "a"
    assert_equal "div", page.find("[data-slot='marker']").tag_name
    refute_includes page.find("[data-slot='marker']")[:class].split, "focus:ring-2"
    [ "https://example.org", "mailto:camp@example.org", "/events", "#dates" ].each do |href|
      render_inline(UI::Marker.new(href: href)) { "x" }
      assert_equal href, page.find("a[data-slot='marker']")[:href]
    end
  end

  def test_a_long_link_stays_in_its_column
    render_inline(UI::Marker.new(href: "/a")) { "x" }
    assert_includes page.find("a[data-slot='marker']")[:class].split, "max-w-full"
  end

  def test_false_is_not_an_address
    render_inline(UI::Marker.new(href: false)) { "x" }
    assert_selector "div[data-slot='marker']:not([href])"
  end

  def test_only_the_href_argument_gives_the_address
    render_inline(UI::Marker.new(href: "/events", "href" => "/other")) { "x" }
    assert_equal 1, rendered_content.scan("href=").size
    assert_equal "/events", page.find("a[data-slot='marker']")[:href]
    render_inline(UI::Marker.new(tag: :a, "href" => "/other")) { "x" }
    assert_selector "a[data-slot='marker']:not([href])"
  end
end
