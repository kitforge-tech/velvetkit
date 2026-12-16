# frozen_string_literal: true

# The button that jumps to the newest message. It shows only when the reader
# has scrolled away from the end, and takes them back to it and starts the
# following again.
class UI::MessageScroller::Button < UI::Base
  def initialize(label: nil, class: nil, **html_attrs)
    @label      = label
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    render(UI::Button.new(variant: :outline, size: :icon_sm,
                          class: cn("absolute bottom-3 start-1/2 -translate-x-1/2 rounded-full shadow-xs " \
                                    "rtl:translate-x-1/2", @user_class),
                          aria: { label: @label || t("ui.message_scroller.jump", default: "Jump to latest message") }, hidden: true,
                          data: { slot: "message-scroller-button", "ui--message-scroller-target": "button",
                                  action: "click->ui--message-scroller#jump", **(@html_attrs[:data] || {}) },
                          **@html_attrs.except(:data))) { render(UI::Icon.new(name: "arrow-down", size: :xs)) }
  end
end
