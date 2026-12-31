# frozen_string_literal: true

# The column of messages inside a UI::MessageScroller. It is a `log`: a
# polite live region that announces the messages added to it, and not the ones
# already there. Set `aria-busy: true` on it while a reply streams, so a screen
# reader waits for the whole reply. Name it with `label:`, "Messages" if left
# out.
class UI::MessageScroller::Content < UI::Base
  def initialize(label: nil, class: nil, **html_attrs)
    @label      = label
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, role: "log", **@html_attrs,
                     aria: { live: "polite", relevant: "additions", label: @label || t("ui.message_scroller.label", default: "Messages"), **(@html_attrs[:aria] || {}) },
                     class: cn("flex min-w-0 flex-col gap-4 p-4 [overflow-wrap:anywhere]", @user_class),
                     data: { slot: "message-scroller-content", "ui--message-scroller-target": "content",
                             **(@html_attrs[:data] || {}) })
  end
end
