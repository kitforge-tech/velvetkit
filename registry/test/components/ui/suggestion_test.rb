# frozen_string_literal: true

require "test_helper"

class UI::SuggestionTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_is_a_submit_button_that_sends_its_label
    render_inline(UI::Suggestion.new(suggestion: "Summarise this page"))
    button = page.find("button[data-slot='suggestion']")
    assert_equal "submit", button[:type]
    assert_equal "message", button[:name]
    assert_equal "Summarise this page", button[:value]
    assert_equal "Summarise this page", button.text
  end

  def test_name_can_be_changed
    render_inline(UI::Suggestion.new(suggestion: "Hi", name: "prompt"))
    assert_equal "prompt", page.find("button")[:name]
  end

  def test_looks_like_a_small_outline_pill_that_does_not_shrink
    render_inline(UI::Suggestion.new(suggestion: "Hi"))
    classes = page.find("button")[:class].split
    assert_includes classes, "rounded-full"
    assert_includes classes, "shrink-0"
    assert_includes classes, "border"
  end

  def test_can_point_at_a_form_and_be_disabled
    render_inline(UI::Suggestion.new(suggestion: "Hi", form: "chat", disabled: true, class: "extra"))
    button = page.find("button", visible: :all)
    assert_equal "chat", button[:form]
    assert button[:disabled]
    assert_includes button[:class].split, "extra"
  end

  def test_a_label_with_markup_characters_is_escaped
    render_inline(UI::Suggestion.new(suggestion: "<b>Hi</b> & bye"))
    assert_equal "<b>Hi</b> & bye", page.find("button").text
    assert_no_selector "button b"
  end

  def test_a_long_suggestion_wraps_in_a_list_that_wraps
    render_inline(UI::Suggestion.new(suggestion: "Hi"))
    classes = page.find("button")[:class].split
    %w[max-w-full whitespace-normal h-auto [overflow-wrap:anywhere]].each do |name|
      assert_includes classes, "group-data-[wrap]/suggestion-list:#{name}"
    end
  end
end
