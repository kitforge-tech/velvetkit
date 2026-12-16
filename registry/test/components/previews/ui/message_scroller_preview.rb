# frozen_string_literal: true

class UI::MessageScrollerPreview < ViewComponent::Preview
  # @label Playground
  # @param count number
  def playground(count: 12)
    render_with_template(template: "ui/message_scroller_preview/conversation", locals: { count: count.to_i })
  end

  # @label Following a reply
  def following_a_reply; render_with_template; end
end
