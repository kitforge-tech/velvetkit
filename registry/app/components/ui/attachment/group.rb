# frozen_string_literal: true

# A row of attachments that scrolls sideways when they do not fit, such as the
# files in a message before it is sent. It is a named group: give it `label:`,
# "Attachments" if left out.
class UI::Attachment::Group < UI::Base
  def initialize(label: nil, class: nil, **html_attrs)
    @label      = label
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    # The padding leaves room for the focus ring, which a scrolling box clips.
    render(UI::ScrollArea.new(orientation: :horizontal, scrollbar: :hover, focusable: false, class: cn("-ms-1 -mt-1", @user_class),
                              role: "group", aria: { label: @label || t("ui.attachment.group", default: "Attachments") },
                              data: { slot: "attachment-group", **(@html_attrs[:data] || {}) },
                              **@html_attrs.except(:data))) do
      tag.div(content, class: "flex w-max min-w-full gap-2 p-1 pb-2")
    end
  end
end
