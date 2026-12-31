# frozen_string_literal: true

# A list of messages that scrolls, and follows the newest one.
#
#   <%= render(UI::MessageScroller.new(class: "h-96")) do |scroller| %>
#     <%= render(UI::MessageScroller::Content.new) do %>
#       ...messages...
#     <% end %>
#     <% scroller.with_button %>
#   <% end %>
#
# While the reader is at the end, new messages and a reply that grows keep the
# end in view. When the reader scrolls up with the wheel, touch or keyboard,
# the following stops and the jump button shows. It starts again when the
# reader gets back to the end or presses the button. It opens at the end.
#
# Give it a height, with a class such as `h-96` or `flex-1` in a column that
# has one. The box takes the keyboard focus so the arrow keys scroll it, and gets
# the focus back from the jump button when that hides. Mark a streaming reply
# with `aria-busy` on UI::MessageScroller::Content.
class UI::MessageScroller < UI::Base
  # The ring is on the root, so it follows the corners of the frame.
  CLASSES = "relative flex min-h-0 flex-col transition-all ring-offset-background " \
            "has-[[data-slot=message-scroller-viewport]:focus]:ring-2 " \
            "has-[[data-slot=message-scroller-viewport]:focus]:ring-primary " \
            "has-[[data-slot=message-scroller-viewport]:focus]:ring-offset-1"

  renders_one :button, UI::MessageScroller::Button

  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs.except(:data), class: cn(CLASSES, @user_class),
      data: { slot: "message-scroller", controller: "ui--message-scroller", **(@html_attrs[:data] || {}) } }
  end
end
