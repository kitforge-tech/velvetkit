# frozen_string_literal: true

# A line that opens to show its detail: the output of a command, the text of
# the agent's reasoning, a list of sources. The trigger is the line, and a
# chevron follows it. It is a UI::Collapsible underneath, so it opens and
# closes without JavaScript, works from the keyboard and is announced as
# expanded or collapsed; and its detail stays in the page while closed, so
# rows nested in it keep their own open state.
#
#   <%= render(UI::Trace::Collapsible.new) do |row| %>
#     <% row.with_trigger do %>
#       <%= render(UI::Trace::Line.new) do %>
#         <%= render(UI::Trace::Icon.new(name: "file-text")) %>
#         <%= render(UI::Trace::Title.new) { "Checked the camp dates" } %>
#       <% end %>
#     <% end %>
#     Spring Camp starts on 14 March.
#   <% end %>
#
# `open: true` starts it open, such as while the step is running. The detail
# is muted; a block with its own background inside it should set
# `text-foreground`.
class UI::Trace::Collapsible < UI::Base
  TRIGGER = "w-auto max-w-full self-start px-0 py-0.5 text-muted-foreground hover:text-foreground"
  CONTENT = "ps-6 text-muted-foreground [overflow-wrap:anywhere]"

  renders_one :trigger

  def initialize(open: false, class: nil, **html_attrs)
    @open       = open
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("min-w-0", @user_class),
      data: { slot: "trace-collapsible", **(@html_attrs[:data] || {}) } }
  end
end
