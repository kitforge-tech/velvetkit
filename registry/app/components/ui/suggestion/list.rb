# frozen_string_literal: true

# The row that holds the UI::Suggestion buttons. It scrolls sideways when the
# suggestions do not fit, and the scrollbar shows on hover. With `wrap: true`
# the suggestions go on more lines instead. Keep the list short: each
# suggestion is a Tab stop.
class UI::Suggestion::List < UI::Base
  def initialize(wrap: false, class: nil, **html_attrs)
    @wrap       = wrap
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    data = { **(@html_attrs[:data] || {}), slot: "suggestion-list" }
    if @wrap
      tag.div(content, **@html_attrs, class: cn("flex flex-wrap gap-2", @user_class), data: data)
    else
      render(UI::ScrollArea.new(orientation: :horizontal, scrollbar: :hover, focusable: false,
                                class: @user_class, data: data, **@html_attrs.except(:data))) do
        tag.div(content, class: "flex w-max min-w-full gap-2 pb-2")
      end
    end
  end
end
