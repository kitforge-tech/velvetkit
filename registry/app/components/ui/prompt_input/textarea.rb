# frozen_string_literal: true

# The box the person types the message in, inside a UI::PromptInput. It grows
# with its text up to `max-h-48`, then scrolls. A placeholder is not a label,
# so it has an `aria-label` too ("Message" unless you pass another).
class UI::PromptInput::Textarea < UI::Base
  CLASSES = "field-sizing-content block max-h-48 min-h-10 w-full resize-none bg-transparent px-3 py-2.5 text-sm " \
            "text-foreground placeholder:text-muted-foreground focus:outline-none " \
            "disabled:cursor-not-allowed disabled:opacity-50"

  def initialize(name: "message", placeholder: nil, label: nil, value: nil, rows: 1,
                 class: nil, **html_attrs)
    @name        = name
    @placeholder = placeholder
    @label       = label
    @value       = value
    @rows        = rows
    @user_class  = binding.local_variable_get(:class)
    @html_attrs  = html_attrs
  end

  def call
    data = { slot: "prompt-input-textarea", "ui--prompt-input-target": "textarea",
             action: "keydown->ui--prompt-input#keydown input->ui--prompt-input#sync",
             **(@html_attrs[:data] || {}) }
    tag.textarea(@value, **@html_attrs, name: @name, rows: @rows, placeholder: @placeholder || t("ui.prompt_input.placeholder", default: "Message"),
                         aria: { label: @label || t("ui.prompt_input.label", default: "Message"), **(@html_attrs[:aria] || {}) },
                         class: cn(CLASSES, @user_class), data: data)
  end
end
