# frozen_string_literal: true

class UI::AttachmentPreview < ViewComponent::Preview
  # @label Playground
  # @param state select { choices: [done, uploading, processing, error] }
  # @param size select { choices: [default, sm] }
  def playground(state: :done, size: :default)
    render_with_template(template: "ui/attachment_preview/card", locals: { state: state.to_sym, size: size.to_sym })
  end

  # @label States
  def states; render_with_template; end

  # @label Image
  def image; render_with_template; end

  # @label Group
  def group; render_with_template; end
end
