# frozen_string_literal: true

require "test_helper"

class UI::ContextMenu::ContentTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_content(**opts)
    render_inline(UI::ContextMenu.new) do |m|
      m.with_trigger { "Area" }
      m.with_content(**opts) do |c|
        c.with_label("File")
        c.with_item("Open", href: "/open")
        c.with_item("Rename", disabled: true)
        c.with_divider
        c.with_item("Delete", variant: :destructive)
      end
    end
  end

  def content = page.find("[data-slot='context-menu-content']", visible: :all)

  def test_is_a_hidden_named_menu
    render_content
    assert content[:hidden]
    assert_equal "menu", content[:role]
    assert_equal "Actions", content["aria-label"]
  end

  def test_label_can_be_set
    render_content("aria-label": "File actions")
    assert_equal "File actions", content["aria-label"]
  end

  def test_uses_the_dropdown_menu_items
    render_content
    assert_selector "a[role='menuitem'][href='/open']", text: "Open", visible: :all
    assert_selector "button[role='menuitem'][data-disabled]", text: "Rename", visible: :all
    assert_selector "[role='menuitem'].text-destructive", text: "Delete", visible: :all
    assert_selector "[role='separator'], hr, [data-slot='menu-separator']", visible: :all
  end

  def test_hears_keys_and_picks_on_the_menu_itself
    render_content
    assert_includes content["data-action"], "keydown->ui--context-menu#keydown"
    assert_includes content["data-action"], "click->ui--context-menu#pick"
  end

  def test_does_not_point_at_the_dropdown_controller
    render_content
    assert_nil content["data-ui--menu-target"]
    assert_no_selector "[data-ui--menu-target='content']", visible: :all
  end

  def test_is_a_floating_surface
    render_content
    %w[z-50 rounded-md border bg-popover shadow-md].each { |c| assert_includes content[:class], c }
  end

  def test_the_menu_itself_draws_no_outline_when_focused
    render_content
    assert_includes content[:class], "outline-none"
  end

  def test_class_passes_through
    render_content(class: "w-56")
    assert_includes content[:class], "w-56"
  end
end
