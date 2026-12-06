# frozen_string_literal: true

require "test_helper"

class UI::ContextMenu::TriggerTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_trigger(menu: {}, **opts)
    render_inline(UI::ContextMenu.new(**menu)) do |m|
      m.with_trigger(**opts) { "Area" }
      m.with_content { |c| c.with_item("Open") }
    end
  end

  def trigger = page.find("[data-ui--context-menu-target='trigger']")

  def test_wraps_its_content
    render_trigger
    assert_selector "[data-ui--context-menu-target='trigger']", text: "Area"
  end

  def test_listens_for_right_click_and_long_press
    render_trigger
    action = trigger["data-action"]
    %w[contextmenu->ui--context-menu#contextmenu pointerdown->ui--context-menu#pressStart
       pointermove->ui--context-menu#pressMove pointerup->ui--context-menu#pressEnd
       pointercancel->ui--context-menu#pressEnd].each { |part| assert_includes action, part }
  end

  def test_is_not_a_tab_stop_by_default
    render_trigger
    assert_nil trigger[:tabindex]
    assert_nil trigger["aria-haspopup"]
  end

  def test_focusable_makes_it_a_tab_stop_that_announces_a_menu
    render_trigger(menu: { focusable: true })
    assert_equal "0", trigger[:tabindex]
    assert_equal "menu", trigger["aria-haspopup"]
  end

  def test_passes_class_and_actions_through
    render_trigger(class: "p-6", data: { action: "click->x#y" })
    assert_includes trigger[:class], "p-6"
    assert_includes trigger["data-action"], "click->x#y"
    assert_includes trigger["data-action"], "contextmenu->ui--context-menu#contextmenu"
  end
end
