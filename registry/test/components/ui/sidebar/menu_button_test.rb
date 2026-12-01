# frozen_string_literal: true

require "test_helper"

class UI::Sidebar::MenuButtonTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_active_button_sets_data_active
    render_inline(UI::Sidebar::MenuButton.new("#", active: true)) { "Dashboard" }
    link = page.find("a", text: "Dashboard")
    assert_equal "true", link[:"data-active"]
    assert_includes link[:class], "data-[active=true]:bg-sidebar-primary/10"
  end

  # Active is a primary tint while hover stays the neutral sidebar accent, so
  # hovering an inactive item can't be mistaken for the current page.
  def test_active_styling_is_distinct_from_hover
    render_inline(UI::Sidebar::MenuButton.new("#", active: true)) { "Dashboard" }
    classes = page.find("a", text: "Dashboard")[:class]
    assert_includes classes, "data-[active=true]:text-sidebar-primary"
    assert_includes classes, "data-[active=true]:font-semibold"
    assert_includes classes, "hover:bg-sidebar-accent"
  end

  def test_pill_shape_fills_the_current_page
    render_inline(UI::Sidebar::MenuButton.new("#", active: true, shape: :pill)) { "Photos" }
    link = page.find("a", text: "Photos")
    assert_equal "pill", link[:"data-shape"]
    assert_includes link[:class], "rounded-full"
    assert_includes link[:class], "h-10"
    refute_includes link[:class].split, "bg-accent"
  end

  def test_allows_aria_current
    render_inline(UI::Sidebar::MenuButton.new("#", current: "page")) { "Dashboard" }
    link = page.find("a", text: "Dashboard")
    assert_equal "page", link[:"aria-current"]
  end

  def test_active_sets_aria_current_page_by_default
    render_inline(UI::Sidebar::MenuButton.new("#", active: true)) { "Dashboard" }
    link = page.find("a", text: "Dashboard")
    assert_equal "page", link[:"aria-current"]
  end

  def test_active_does_not_override_explicit_current
    render_inline(UI::Sidebar::MenuButton.new("#", active: true, current: "step")) { "Dashboard" }
    link = page.find("a", text: "Dashboard")
    assert_equal "step", link[:"aria-current"]
  end

  def test_icon_shape_fills_the_current_section_and_names_it_in_a_tooltip
    render_inline(UI::Sidebar::MenuButton.new("/projects", shape: :icon, active: true)) do
      '<svg></svg><span>Projects</span>'.html_safe
    end
    link = page.find("a[href='/projects']")
    assert_equal "icon", link[:"data-shape"]
    assert_includes link[:class], "size-8"
    assert_includes link[:class], "data-[active=true]:bg-sidebar-primary/15"
    # The text stays in the button, clipped, as its name.
    assert_selector "a[href='/projects'] span", text: "Projects"
    assert_selector "[data-controller=ui--tooltip] [role=tooltip]", text: "Projects", visible: :all
  end

  def test_a_tooltip_of_its_own
    render_inline(UI::Sidebar::MenuButton.new("#", tooltip: "Go home")) { "Home" }
    assert_selector "[role=tooltip]", text: "Go home", visible: :all
  end

  def test_no_tooltip_unless_asked_for
    render_inline(UI::Sidebar::MenuButton.new("#")) { "Home" }
    assert_no_selector "[data-controller=ui--tooltip]"
  end

  def test_block_shape_fills_the_current_page_without_a_bar
    render_inline(UI::Sidebar::MenuItem.new) do |item|
      item.with_menu_button("#", active: true, shape: :block) { "Inbox" }
    end
    link = page.find("a", text: "Inbox")
    assert_equal "block", link[:"data-shape"]
    assert_includes link[:class], "rounded-lg"
    assert_includes link[:class], "data-[active=true]:bg-sidebar-primary/15"
    # The edge bar is for the default shape only.
    assert_includes page.find("li")[:class], "has-[[data-active=true][data-shape=default]]:before:opacity-100"
  end

  def test_a_section_button_shows_its_panel_without_loading_a_page
    render_inline(UI::Sidebar::MenuButton.new(section: "inbox", shape: :icon, active: true)) do
      '<svg></svg><span>Inbox</span>'.html_safe
    end
    button = page.find("button[type=button][data-section=inbox]")
    assert_equal "ui--sidebar#showSection", button[:"data-action"]
    assert_equal "inbox", button[:"data-ui--sidebar-section-param"]
    assert_equal UI::Sidebar.section_id("inbox"), button[:"aria-controls"]
    assert_equal "true", button[:"aria-expanded"]
    # It shows a panel rather than being the current page.
    assert_nil button[:"aria-current"]
    assert_no_selector "a"
  end

  def test_an_icon_button_widens_to_show_its_name_when_no_panel_is_beside_the_rail
    render_inline(UI::Sidebar::MenuButton.new("/", shape: :icon)) { '<svg></svg><span>Home</span>'.html_safe }
    link = page.find("a[href='/']")
    assert_includes link[:class], "size-8"
    assert_includes link[:class], "group-[:has([data-nested=rail]):not(:has([data-nested=panel]:not([hidden])))]:w-full"
    # The name stays in the button, clipped, so it's still its name.
    assert_selector "a[href='/'] span", text: "Home"
  end
end
