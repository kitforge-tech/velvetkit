# frozen_string_literal: true

# What the code is: a file name, "Terminal", a language. Put an icon first if
# you want one. A long title ends with "…".
class UI::CodeBlock::Title < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs, class: cn("min-w-0 truncate font-mono [&>svg]:me-px [&>svg]:align-[-0.125em]", @user_class),
                     data: { slot: "code-block-title", **(@html_attrs[:data] || {}) })
  end
end
