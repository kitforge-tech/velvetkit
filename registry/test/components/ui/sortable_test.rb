# frozen_string_literal: true

require "test_helper"

class UI::SortableTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_list(**options)
    render_inline(UI::Sortable.new(**options)) do |list|
      list.with_item(value: 1, label: "Design") { "Design" }
      list.with_item(value: 2, label: "Build") { "Build" }
    end
  end

  def test_renders_a_list_of_items_with_grips
    render_list
    assert_selector "[data-controller='ui--sortable'] > ul > li[data-ui--sortable-target='item']", count: 2
    assert_selector "li[data-value='1'] button[aria-label='Move Design'][data-ui--sortable-handle]"
    assert_selector "[aria-live='polite'][data-ui--sortable-target='status']", visible: :all
  end

  def test_name_posts_the_values_in_order
    render_list(name: "ids[]")
    assert_equal %w[1 2], page.all("li input[type='hidden'][name='ids[]']", visible: :all).map { |input| input[:value] }
  end

  def test_without_a_handle_the_item_is_focused_instead
    render_list(handle: false)
    assert_selector "li[tabindex='0'][aria-label='Move Design']"
    assert_no_selector "button"
  end

  def test_layout_and_classes
    render_list(layout: :grid, class: "gap-6")
    classes = page.find("ul")[:class].split
    assert_includes classes, "grid"
    assert_includes classes, "gap-6"
    refute_includes classes, "gap-3"
  end

  def test_keeps_the_callers_controller_and_attributes
    render_list(id: "tasks", data: { controller: "board" })
    assert_selector "#tasks[data-controller='ui--sortable board']"
  end
end
