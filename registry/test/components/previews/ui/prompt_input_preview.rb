# frozen_string_literal: true

class UI::PromptInputPreview < ViewComponent::Preview
  # @label Playground
  # @param status select { choices: [ready, submitted, streaming, error] }
  # @param placeholder text
  def playground(status: :ready, placeholder: "Ask the agent")
    render(UI::PromptInput.new(url: "#", status: status.to_s, class: "max-w-xl", onsubmit: "event.preventDefault()")) do |input|
      input.with_submit
      render(UI::PromptInput::Textarea.new(placeholder: placeholder))
    end
  end

  # @label Ready
  def ready; render_with_template; end

  # @label Working
  def working; render_with_template; end

  # @label With tools
  def with_tools; render_with_template; end
end
