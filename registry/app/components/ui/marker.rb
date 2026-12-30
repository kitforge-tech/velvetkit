# frozen_string_literal: true

# One muted line in a chat for something the system did: not something a
# person or the agent said. "Read 4 documents", "Moved to Spring Camp",
# "Reading the camp notes", or a date such as "Today". Words that someone said
# go in a UI::Message.
#
#   <%= render(UI::Marker.new) do %>
#     <%= render(UI::Marker::Icon.new(name: "check")) %>
#     <%= render(UI::Marker::Content.new) { "Read 4 documents" } %>
#   <% end %>
#
#   <%= render(UI::Marker.new(variant: :separator)) do %>
#     <%= render(UI::Marker::Content.new) { "Today" } %>
#   <% end %>
#
# `variant:` is `:default` (an inline line) or `:separator` (the text between
# a rule on each side). Keep a separator's text short, since it does not wrap.
#
# A marker has no role. For one that reports progress, such as "Reading the
# camp notes" with a UI::Spinner, add `role: "status"` so a screen reader
# announces it politely. A separator with text needs no role: do not add
# `role="separator"`, which would hide its text. A marker that goes somewhere
# takes `href:` and becomes a link, with the focus ring; `tag: :button` makes a
# button. An address that is not http, https, mailto, a path or an anchor makes
# no link.
class UI::Marker < UI::Base
  include UI::Base::SafeHref

  VARIANTS = %i[default separator].freeze

  variants(
    base: "flex min-w-0 items-center gap-2 text-sm text-muted-foreground",
    variants: {
      variant: {
        default:   "",
        separator: "gap-3 before:h-px before:flex-1 before:bg-border after:h-px after:flex-1 after:bg-border"
      }
    },
    defaults: { variant: :default }
  )

  def initialize(variant: :default, tag: :div, href: nil, class: nil, **html_attrs)
    @variant    = VARIANTS.include?(variant&.to_sym) ? variant.to_sym : :default
    @href       = safe_href(href)
    @tag        = @href ? :a : (tag || :div).to_sym
    @user_class = binding.local_variable_get(:class)
    @html_attrs = without_href(html_attrs)
  end

  def interactive?
    %i[a button].include?(@tag)
  end

  def root_attrs
    attrs = { **@html_attrs,
              class: cn(variant_classes(variant: @variant),
                        ("w-fit max-w-full rounded-md hover:text-foreground #{UI::Base::FOCUS_RING}" if interactive?), @user_class),
              data: { slot: "marker", variant: @variant, **(@html_attrs[:data] || {}) } }
    attrs[:href] = @href if @href
    attrs[:type] = @html_attrs.fetch(:type, "button") if @tag == :button
    attrs
  end

  def call
    content_tag(@tag, content, **root_attrs)
  end
end
