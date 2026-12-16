# frozen_string_literal: true

# The code itself, in a <pre><code>. Pass plain text and it is escaped. To show
# it highlighted, pass the HTML your highlighter made (Rouge, for example) as
# `html_safe` markup: the kit has no highlighter, and the colours of the
# tokens come from your own CSS.
#
# Long lines scroll sideways; `wrap: true` wraps them. Cap the height with a
# class such as `max-h-64`. The box takes the keyboard focus so the arrow keys
# scroll it; on a short block that never scrolls, pass `focusable: false`.
# The text always reads left to right, as code does in a right-to-left page.
class UI::CodeBlock::Content < UI::Base
  def initialize(language: nil, wrap: false, focusable: true, class: nil, **html_attrs)
    @language   = language
    @wrap       = wrap
    @focusable  = focusable
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    pre_class = cn("block overflow-auto p-3 font-mono text-[13px] leading-relaxed focus-visible:outline-none",
                   (@wrap ? "whitespace-pre-wrap break-words" : "whitespace-pre"), @user_class)
    attrs = { **@html_attrs, class: pre_class, dir: "ltr",
              data: { slot: "code-block-content", language: @language, wrap: @wrap.presence,
                      "ui--code-block-target": "content", **(@html_attrs[:data] || {}) } }
    attrs[:tabindex] = 0 if @focusable
    tag.pre(**attrs) { tag.code(content) }
  end
end
