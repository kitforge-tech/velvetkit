# frozen_string_literal: true

# The row of buttons at the start of the footer of a UI::PromptInput: attach a
# file, pick an agent, pick a model. They are ordinary buttons. Name each one
# with `aria-label`, because they are icons.
class UI::PromptInput::Tools < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs, class: cn("flex min-w-0 items-center gap-1", @user_class),
                     data: { slot: "prompt-input-tools", **(@html_attrs[:data] || {}) })
  end
end
