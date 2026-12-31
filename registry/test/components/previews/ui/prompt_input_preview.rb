# frozen_string_literal: true

class UI::PromptInputPreview < ViewComponent::Preview
  # @label Playground
  # @param status select { choices: [ready, submitted, streaming, error] }
  # @param placeholder text
  def playground(status: :ready, placeholder: "Ask the agent")
    render_with_template(locals: { status: status.to_s, placeholder: placeholder })
  end

  # @label Ready
  def ready; render_with_template; end

  # @label Working
  def working; render_with_template; end

  # @label Error
  def error; render_with_template; end

  # @label With tools
  def with_tools; render_with_template; end
end
