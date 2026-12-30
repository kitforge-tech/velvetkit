# frozen_string_literal: true

class UI::MessageScrollerPreview < ViewComponent::Preview
  # @label Playground
  # @param count number "From 1 to 50"
  def playground(count: 12)
    render_with_template(template: "ui/message_scroller_preview/conversation", locals: { count: count.to_i.clamp(1, 50) })
  end

  # @label Following a reply
  def following_a_reply; render_with_template; end
end
