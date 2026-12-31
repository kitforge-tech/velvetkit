# frozen_string_literal: true

# A short prompt the person can send in one click, like "Summarise this page".
# It is a button, and its label is the message that it sends, word for word.
#
#   <%= render(UI::Suggestion::List.new) do %>
#     <%= render(UI::Suggestion.new(suggestion: "Summarise this page")) %>
#     <%= render(UI::Suggestion.new(suggestion: "List what is overdue")) %>
#   <% end %>
#
# It is a submit button with `name` ("message") and `value` set, so inside the
# chat form it posts that field with no JavaScript. Put it in the form of a
# UI::PromptInput, or point it at that form from outside with `form: "id"`.
# Your app reads `params[:message]` as it does for typed text.
#
# Write the suggestions after the message box in the page. Without JavaScript the
# browser sends the fields in page order and Rails keeps the last one, so an
# empty box that comes later would win. To show the row above the box, put both
# in a flex column and give the list `class: "order-first"`.
#
# Hide the row, or pass `disabled: true`, while the agent works.
class UI::Suggestion < UI::Base
  # In a list that wraps, a long suggestion wraps too. One line keeps its height.
  CLASSES = "shrink-0 rounded-full group-data-[wrap]/suggestion-list:h-auto group-data-[wrap]/suggestion-list:min-h-8 " \
            "group-data-[wrap]/suggestion-list:max-w-full group-data-[wrap]/suggestion-list:rounded-2xl " \
            "group-data-[wrap]/suggestion-list:py-1.5 group-data-[wrap]/suggestion-list:text-start " \
            "group-data-[wrap]/suggestion-list:whitespace-normal group-data-[wrap]/suggestion-list:[overflow-wrap:anywhere]"

  def initialize(suggestion:, name: "message", class: nil, **html_attrs)
    @suggestion = suggestion
    @name       = name
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    render(UI::Button.new(variant: :outline, size: :sm, type: :submit,
                          class: cn(CLASSES, @user_class),
                          name: @name, value: @suggestion,
                          data: { slot: "suggestion", **(@html_attrs[:data] || {}) },
                          **@html_attrs.except(:data))) { @suggestion }
  end
end
