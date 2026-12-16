# frozen_string_literal: true

# Copies the code of its UI::CodeBlock. It copies the text of the code, not the
# markup of a highlighter. To copy something else, such as the command without
# its `$` prompt, pass it as `value:`.
#
# For about two seconds the icon is a check, and a polite live region says
# "Copied", or "Couldn't copy" if the browser refuses. Copying needs a secure
# page (HTTPS or localhost). Turn the button off with `disabled: true` while a
# block still streams in.
class UI::CodeBlock::CopyButton < UI::Base
  def initialize(value: nil, label: nil, class: nil, **html_attrs)
    @value      = value
    @label      = label
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def label = @label || t("ui.code_block.copy", default: "Copy")

  def call
    data = { slot: "code-block-copy", action: "click->ui--code-block#copy",
             "copied-label": t("ui.code_block.copied", default: "Copied"),
             "failed-label": t("ui.code_block.failed", default: "Couldn't copy"),
             **(@html_attrs[:data] || {}) }
    data[:value] = @value unless @value.nil?
    safe_join([
      render(UI::Button.new(variant: :ghost, size: :icon_sm, class: @user_class, aria: { label: label },
                            data: data, **@html_attrs.except(:data))) do
        safe_join([
          render(UI::Icon.new(name: "copy", size: :xs, class: "group-data-[copied]/code-block:hidden group-data-[failed]/code-block:hidden")),
          render(UI::Icon.new(name: "check", size: :xs, class: "hidden group-data-[copied]/code-block:block")),
          render(UI::Icon.new(name: "x", size: :xs, class: "hidden text-destructive group-data-[failed]/code-block:block"))
        ])
      end,
      tag.span("", class: "sr-only", role: "status", data: { "ui--code-block-target": "status" })
    ])
  end
end
