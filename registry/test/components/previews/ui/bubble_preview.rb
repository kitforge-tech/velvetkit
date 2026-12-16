# frozen_string_literal: true

class UI::BubblePreview < ViewComponent::Preview
  # @label Playground
  # @param variant select { choices: [default, secondary, muted, tinted, outline, ghost, destructive] }
  # @param align select { choices: [start, end] }
  # @param text text
  def playground(variant: :muted, align: :start, text: "I checked the registry output and removed the stale route.")
    render(UI::Bubble.new(variant: variant.to_sym, align: align.to_sym)) { |bubble| bubble.with_content { text } }
  end

  # @label Variants
  def variants; render_with_template; end

  # @label Alignment
  def alignment; render_with_template; end

  # @label Group
  def group; render_with_template; end

  # @label Reactions
  def reactions; render_with_template; end

  # @label Links and Buttons
  def links_and_buttons; render_with_template; end

  # @label Long Content
  def long_content; render_with_template; end
end
