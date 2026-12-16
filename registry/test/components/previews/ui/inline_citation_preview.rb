# frozen_string_literal: true

class UI::InlineCitationPreview < ViewComponent::Preview
  # @label Playground
  # @param url text
  # @param title text
  # @param description text
  def playground(url: "https://www.example.org/spring-camp", title: "Spring Camp 2027",
                 description: "Dates, places and how to sign up.")
    render(UI::InlineCitation.new(url: url, title: title, description: description.presence))
  end

  # @label In a sentence
  def in_a_sentence; render_with_template; end

  # @label With a quote
  def with_a_quote; render_with_template; end

  # @label Not a link
  def not_a_link; render_with_template; end
end
