# frozen_string_literal: true

# One step: an icon, a title, optionally a description and a trailing icon.
# `status:` is `:running`, `:error` or `:pending`; leave it out for work that is
# done. A line is a span, so it is not a tab stop; see UI::Trace.
class UI::Trace::Line < UI::Base
  STATUSES = %i[running error pending].freeze

  variants(
    base: "group/trace-line flex min-w-0 items-center gap-2 text-sm text-muted-foreground " \
          "transition-colors",
    variants: {
      status: {
        none:    "",
        running: "",
        error:   "text-destructive",
        pending: "text-muted-foreground/60"
      }
    },
    defaults: { status: :none }
  )

  def initialize(status: nil, class: nil, **html_attrs)
    @status     = STATUSES.include?(status&.to_sym) ? status.to_sym : nil
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn(variant_classes(status: @status || :none), @user_class),
      data: { slot: "trace-line", **(@status ? { status: @status } : {}), **(@html_attrs[:data] || {}) } }
  end
end
