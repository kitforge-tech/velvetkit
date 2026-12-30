# frozen_string_literal: true

class UI::MessagePreview < ViewComponent::Preview
  # @label Playground
  # @param align select { choices: [start, end] }
  # @param text text
  def playground(align: :start, text: "Spring Camp starts on 14 March.")
    render(UI::Message.new(align: align.to_sym)) do |message|
      message.with_content do
        if align.to_s == "end"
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

  # @label Waiting for a reply
  def waiting; render_with_template; end

  # @label Stopped
  def stopped; render_with_template; end

  # @label Failed reply
  def failed_reply; render_with_template; end

  # @label Failed Message
  def failed; render_with_template; end

  # @label Long Content
  def long_content; render_with_template; end
end
