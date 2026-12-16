# frozen_string_literal: true

class UI::MarkerPreview < ViewComponent::Preview
  # @label Playground
  # @param variant select { choices: [default, separator] }
  # @param text text
  def playground(variant: :default, text: "Explored 4 files")
    render(UI::Marker.new(variant: variant.to_sym)) do
      safe_join([
        (render(UI::Marker::Icon.new(name: "check")) if variant.to_s == "default"),
        render(UI::Marker::Content.new) { text }
      ].compact)
    end
  end

  # @label Status
  def status; render_with_template; end

  # @label Separator
  def separator; render_with_template; end

  # @label In progress
  def in_progress; render_with_template; end

  # @label Link
  def link; render_with_template; end

  # @label In a conversation
  def in_a_conversation; render_with_template; end
end
