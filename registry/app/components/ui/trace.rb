# frozen_string_literal: true

# The steps an agent takes in one turn, each a line: "Searched for
# Spring Camp", "Read the volunteer list", "Could not open the March report".
# Reasoning, tool calls, plans and sources are all traces with a different line in them.
#
#   <%= render(UI::Trace.new) do %>
#     <%= render(UI::Trace::Line.new) do %>
#       <%= render(UI::Trace::Icon.new(name: "search")) %>
#       <%= render(UI::Trace::Title.new) { "Searched for Spring Camp" } %>
#       <%= render(UI::Trace::Description.new) { "8 results" } %>
#     <% end %>
#   <% end %>
#
# A line is only a line: a span, not a button. To make it do something, wrap
# it in what does that, and it takes that element's keyboard and focus: a
# link, a UI::Dialog or UI::Sheet trigger, or a UI::Trace::Collapsible to open
# a detail under it. Trace styles a link that wraps a line, so the line reads
# the same either way.
#
# Say the state in the title as well as in `status:`, in the tense that fits:
# "Write the reminder" (pending), "Checking consent forms" (running), "Read the
# volunteer list" (done), "Could not open the March report" (error). The status is shown with colour
# and motion, which a screen reader doesn't get.
class UI::Trace < UI::Base
  CLASSES = "flex min-w-0 flex-col gap-1.5 text-sm " \
            "[&>a]:rounded-md [&>a]:transition-all [&>a]:focus:outline-none [&>a]:focus:ring-2 " \
            "[&>a]:focus:ring-primary [&>a]:focus:ring-offset-1 [&>a]:ring-offset-background " \
            "[&>a:hover_[data-slot=trace-line]]:text-foreground"

  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn(CLASSES, @user_class),
      data: { slot: "trace", **(@html_attrs[:data] || {}) } }
  end
end
