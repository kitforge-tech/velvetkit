# frozen_string_literal: true

require "test_helper"

class UI::ContextMenuTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_menu(**opts)
    render_inline(UI::ContextMenu.new(**opts)) do |menu|
      menu.with_trigger(class: "h-32 border") { "Right-click here" }
      menu.with_content do |content|
        content.with_label("File")
        content.with_item("Open")
        content.with_item("Rename", disabled: true)
        content.with_divider
        content.with_item("Delete", variant: :destructive)
      end
    end
  end

  def test_renders_the_trigger_and_the_hidden_menu
    render_menu
    assert_selector "[data-slot='context-menu'][data-controller='ui--context-menu']"
    assert_text "Right-click here"
    assert_selector "[data-slot='context-menu-content'][hidden][role='menu']", visible: :all
    assert_selector "[role='menuitem']", count: 3, visible: :all
  end

  def test_has_the_targets_the_controller_needs
    render_menu
    assert_selector "[data-ui--context-menu-target='trigger']"
    assert_selector "[data-ui--context-menu-target='anchor']", visible: :all
    assert_selector "[data-ui--context-menu-target='content']", visible: :all
  end

  def test_anchor_is_a_hidden_point
    render_menu
    anchor = page.find("[data-ui--context-menu-target='anchor']", visible: :all)
    assert_equal "true", anchor["aria-hidden"]
    assert_includes anchor[:class], "fixed"
    assert_includes anchor[:class], "size-0"
  end

  def test_disabled_is_passed_to_the_controller
    render_menu(disabled: true)
    assert_selector "[data-ui--context-menu-disabled-value='true']"
  end

  def test_not_disabled_by_default
    render_menu
    assert_selector "[data-ui--context-menu-disabled-value='false']"
  end

  def test_class_and_attribute_passthrough
    render_menu(class: "mx-auto", id: "files", data: { test: "x" })
    assert_selector "#files.mx-auto[data-test='x'][data-controller='ui--context-menu']"
  end

  def test_ids_share_the_menu_id
    render_menu(id: "files")
    assert_selector "[id='ui-context-menu-trigger-files']"
    assert_selector "[id='ui-context-menu-content-files']", visible: :all
  end
end
