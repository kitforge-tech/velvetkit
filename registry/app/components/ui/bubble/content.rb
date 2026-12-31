# frozen_string_literal: true

# The visible surface of a UI::Bubble. Its colours come from the bubble's
# `variant:`. `tag: :button` or `href:` makes it a real button or link, with
# the kit's focus ring; a bubble that does something should never be a div.
# An address that is not http, https, mailto, a path or an anchor makes no link.
class UI::Bubble::Content < UI::Base
  include UI::Base::SafeHref

  CLASSES = "block w-fit max-w-full min-w-0 rounded-2xl px-3.5 py-2 text-start text-sm leading-relaxed " \
            "[overflow-wrap:anywhere] " \
            "group-data-[variant=default]/bubble:bg-primary group-data-[variant=default]/bubble:text-primary-foreground " \
            "group-data-[variant=secondary]/bubble:bg-secondary group-data-[variant=secondary]/bubble:text-secondary-foreground " \
            "group-data-[variant=muted]/bubble:bg-muted group-data-[variant=muted]/bubble:text-foreground " \
            "group-data-[variant=tinted]/bubble:bg-primary/10 group-data-[variant=tinted]/bubble:text-foreground " \
            "group-data-[variant=outline]/bubble:border group-data-[variant=outline]/bubble:border-input " \
            "group-data-[variant=outline]/bubble:bg-background group-data-[variant=outline]/bubble:text-foreground " \
            "group-data-[variant=ghost]/bubble:p-0 group-data-[variant=ghost]/bubble:text-foreground " \
            "group-data-[variant=destructive]/bubble:bg-destructive/10 group-data-[variant=destructive]/bubble:text-foreground"

  def initialize(tag: :div, href: nil, class: nil, **html_attrs)
    @href       = safe_href(href)
    @tag        = @href ? :a : (tag || :div).to_sym
    @user_class = binding.local_variable_get(:class)
    @html_attrs = without_href(html_attrs)
  end

  def interactive?
    %i[a button].include?(@tag)
  end

  def root_attrs
    attrs = { **@html_attrs, class: cn(CLASSES, ("cursor-pointer #{UI::Base::FOCUS_RING}" if interactive?), @user_class),
              data: { slot: "bubble-content", **(@html_attrs[:data] || {}) } }
    attrs[:href] = @href if @href
    attrs[:type] = @html_attrs.fetch(:type, "button") if @tag == :button
    attrs
  end

  def call
    content_tag(@tag, content, **root_attrs)
  end
end
