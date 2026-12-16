# frozen_string_literal: true

# The bar above the code in a UI::CodeBlock: a title on one side and actions on
# the other.
class UI::CodeBlock::Header < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs,
            class: cn("flex items-center justify-between gap-2 border-b px-3 py-1.5 text-xs text-muted-foreground", @user_class),
            data: { slot: "code-block-header", **(@html_attrs[:data] || {}) })
  end
end
