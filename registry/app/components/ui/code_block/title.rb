# frozen_string_literal: true

# What the code is: a file name, "Terminal", a language. Put an icon first if
# you want one.
class UI::CodeBlock::Title < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs, class: cn("flex min-w-0 items-center gap-2 truncate font-mono", @user_class),
                     data: { slot: "code-block-title", **(@html_attrs[:data] || {}) })
  end
end
