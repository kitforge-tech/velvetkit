require "test_helper"

# The AI components guide: its list says which components exist in the
# registry, and the sidebar groups them.
class AiComponentsTest < ActionDispatch::IntegrationTest
  test "every entry names a unique component, and the available ones have a page" do
    names = AiComponents.all.map(&:name)
    assert_equal names.uniq, names
    assert_includes AiComponents.component_names, "bubble"
    assert_includes AiComponents.component_names, "message"
    assert_equal AiComponents.all.size, AiComponents.grouped.values.sum(&:size)
  end

  test "the guide lists every component with its status and links the available ones" do
    get doc_path("ai_components")
    assert_response :success
    AiComponents.all.each { |entry| assert_select "li", text: /#{Regexp.escape(entry.title)}/ }
    AiComponents.available.each do |entry|
      assert_select "li a[href=?]", component_path(entry.component_name, anchor: entry.anchor), text: entry.title
      assert_select "li", text: /#{Regexp.escape(entry.title)}.*Available/m
    end
    planned = AiComponents.all.reject(&:available?).first
    if planned
      assert_select "li", text: /#{Regexp.escape(planned.title)}.*Planned/m
      assert_select "li a", text: planned.title, count: 0
    else
      assert_select "li", text: /Planned/, count: 0
    end
  end

  test "a pattern built from another component links to that component's page, at its example" do
    confirmation = AiComponents.all.find { _1.name == "confirmation" }
    assert confirmation.recipe?
    assert_equal "item", confirmation.component_name
    get doc_path("ai_components")
    assert_select "li a[href=?]", component_path("item", anchor: "confirmation"), text: "Confirmation"
    assert_select "li a[href=?]", component_path("item"), text: "Item"
    get component_path("item")
    assert_select "##{confirmation.anchor}"
  end

  test "every pattern has an example on the page of the component it is built with" do
    AiComponents.all.select(&:recipe?).each do |entry|
      get component_path(entry.component_name)
      assert_response :success
      assert_select "##{entry.anchor}", 1, "#{entry.title} has no example on the #{entry.component_name} page"
      assert_select "[data-icon-missing]", count: 0
    end
  end

  test "the guide shows a live conversation and its code" do
    get doc_path("ai_components")
    assert_select "[data-slot=message]", minimum: 2
    assert_select "[data-slot=bubble]", minimum: 1
    assert_select "[data-slot=message-footer] button[aria-label=Copy]"
    assert_select "[data-icon-missing]", count: 0
  end

  test "the sidebar has an AI components section, and the general list leaves those out" do
    get doc_path("ai_components")
    assert_select "nav[aria-label=Documentation] p", text: "AI components"
    assert_select "nav[aria-label=Documentation] a[href=?][aria-current=page]", doc_path("ai_components")
    # The nav is rendered twice (sidebar and phone sheet): one link in each.
    navs = css_select("nav[aria-label=Documentation]").size
    assert_select "nav[aria-label=Documentation] a[href=?]", component_path("bubble"), count: navs
    assert_select "nav[aria-label=Documentation] a[href=?]", doc_path("ai_components"), count: navs
  end
end
