# frozen_string_literal: true

# A block of code, with a title and a copy button.
#
#   <%= render(UI::CodeBlock.new) do %>
#     <%= render(UI::CodeBlock::Header.new) do %>
#       <%= render(UI::CodeBlock::Title.new) { "Terminal" } %>
#       <%= render(UI::CodeBlock::Actions.new) { render(UI::CodeBlock::CopyButton.new) } %>
#     <% end %>
#     <%= render(UI::CodeBlock::Content.new) { "bin/rails server" } %>
#   <% end %>
#
# The parts are all optional: a block can be only a UI::CodeBlock::Content.
# The kit has no highlighter. For colours, pass the HTML of your own
# highlighter (Rouge, for example) to UI::CodeBlock::Content as html_safe markup.
class UI::CodeBlock < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs.except(:data),
            class: cn("group/code-block min-w-0 overflow-hidden rounded-lg border bg-muted/50 text-foreground", @user_class),
            data: { slot: "code-block", controller: "ui--code-block", **(@html_attrs[:data] || {}) })
  end
end
