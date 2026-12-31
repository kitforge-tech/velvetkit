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
# Do that only when the highlighter escapes the code. For code that a model
# wrote, read "Text from a model" in the guide:
# https://velvetkit.com/docs/ai_components
class UI::CodeBlock < UI::Base
  # The ring is on the root, because the root clips what is inside it.
  CLASSES = "group/code-block w-full min-w-0 overflow-hidden rounded-lg border bg-muted/50 text-foreground " \
            "transition-all ring-offset-background " \
            "has-[[data-slot=code-block-content]:focus]:ring-2 has-[[data-slot=code-block-content]:focus]:ring-primary " \
            "has-[[data-slot=code-block-content]:focus]:ring-offset-1"

  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs.except(:data),
            class: cn(CLASSES, @user_class),
            data: { slot: "code-block", controller: "ui--code-block", **(@html_attrs[:data] || {}) })
  end
end
