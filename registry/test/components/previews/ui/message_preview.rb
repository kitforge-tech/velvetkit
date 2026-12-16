# frozen_string_literal: true

class UI::MessagePreview < ViewComponent::Preview
  # @label Playground
  # @param align select { choices: [start, end] }
  # @param text text
  def playground(align: :start, text: "Install Dialog, then open it from the gear button.")
    end_side = align.to_s == "end"
    render(UI::Message.new(align: align.to_sym)) do |message|
      message.with_avatar(fallback: end_side ? "You" : "AI", alt: end_side ? "You" : "Assistant")
      message.with_content do
        if end_side
          render(UI::Bubble.new(variant: :muted, align: :end)) { |bubble| bubble.with_content { text } }
        else
          text
        end
      end
    end
  end

  # @label Conversation
  def conversation; render_with_template; end

  # @label Actions
  def actions; render_with_template; end

  # @label Failed Message
  def failed; render_with_template; end

  # @label Long Content
  def long_content; render_with_template; end
end
