# frozen_string_literal: true

# The buttons at the end of the header of a UI::CodeBlock, such as
# UI::CodeBlock::CopyButton.
class UI::CodeBlock::Actions < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs, class: cn("flex shrink-0 items-center gap-1", @user_class),
                     data: { slot: "code-block-actions", **(@html_attrs[:data] || {}) })
  end
end
