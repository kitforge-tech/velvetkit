# frozen_string_literal: true

require "test_helper"

class UI::Sidebar::WrapperTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_renders_controller_and_css_vars
    render_inline(UI::Sidebar::Wrapper.new) { "x" }
    wrapper = page.find("[data-controller~='ui--sidebar']")
    assert_includes wrapper[:class], "group/sidebar-wrapper"
    assert_includes wrapper[:style], "--sidebar-width:"
  end

  def test_without_a_header_nothing_sits_above_the_sidebar
    render_inline(UI::Sidebar::Wrapper.new) { "x" }
    wrapper = page.find("[data-slot=sidebar-wrapper]")
    assert_includes wrapper[:style], "--header-height: 0px"
    assert_no_selector "header"
    refute_includes wrapper[:class], "flex-col"
  end

  def test_a_header_stretches_across_above_the_sidebar
    render_inline(UI::Sidebar::Wrapper.new(header_height: "4rem")) do |wrapper|
      wrapper.with_header(class: "px-4") { "Logo" }
      "Body"
    end
    wrapper = page.find("[data-slot=sidebar-wrapper]")
    assert_includes wrapper[:style], "--header-height: 4rem"
    assert_includes wrapper[:class], "flex-col"
    header = page.find("header[data-slot=sidebar-wrapper-header]", text: "Logo")
    assert_includes header[:class], "sticky"
    assert_includes header[:class], "h-(--header-height)"
    assert_includes header[:class], "px-4"
    assert_selector "[data-slot=sidebar-wrapper-body]", text: "Body"
  end

  def test_sidebar_width_and_a_style_of_its_own
    render_inline(UI::Sidebar::Wrapper.new(sidebar_width: "20rem", style: "color: red")) { "x" }
    style = page.find("[data-slot=sidebar-wrapper]")[:style]
    assert_includes style, "--sidebar-width: 20rem"
    assert_includes style, "color: red"
  end
end
