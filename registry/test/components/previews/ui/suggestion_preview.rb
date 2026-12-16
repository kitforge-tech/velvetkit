# frozen_string_literal: true

class UI::SuggestionPreview < ViewComponent::Preview
  # @label Playground
  # @param text text
  def playground(text: "Summarise this page")
    render(UI::Suggestion.new(suggestion: text))
  end

  # @label Scrolling row
  def scrolling_row; render_with_template; end

  # @label Wrapped
  def wrapped; render_with_template; end

  # @label In a prompt input
  def in_a_prompt_input; render_with_template; end
end
