# frozen_string_literal: true

require "test_helper"

class UI::Item::MediaTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_default_leaves_the_media_as_it_is
    render_inline(UI::Item::Media.new) { "x" }
    node = page.find("[data-slot='item-media']")
    assert_equal "default", node["data-variant"]
    refute_includes node[:class].split, "size-8"
    assert_includes node[:class].split, "shrink-0"
  end

  def test_icon_variant_frames_a_small_square
    render_inline(UI::Item::Media.new(variant: :icon)) { "x" }
    classes = page.find("[data-slot='item-media']")[:class].split
    assert_includes classes, "size-8"
    assert_includes classes, "border"
    assert_includes classes, "bg-muted"
  end

  def test_image_variant_crops_a_picture
    render_inline(UI::Item::Media.new(variant: :image)) { "x" }
    classes = page.find("[data-slot='item-media']")[:class].split
    assert_includes classes, "size-10"
    assert_includes classes, "overflow-hidden"
  end

  def test_unknown_variant_falls_back_to_default
    render_inline(UI::Item::Media.new(variant: :huge)) { "x" }
    assert_equal "default", page.find("[data-slot='item-media']")["data-variant"]
  end

  def test_class_passthrough
    render_inline(UI::Item::Media.new(variant: :icon, class: "size-10")) { "x" }
    classes = page.find("[data-slot='item-media']")[:class].split
    assert_includes classes, "size-10"
    refute_includes classes, "size-8"
  end
end
