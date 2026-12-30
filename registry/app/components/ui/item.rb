# frozen_string_literal: true

# A row for one thing in a list: an icon or picture, a title and description,
# and actions. A setting, a person, a file, a link, a question the agent asks.
#
#   <%= render(UI::Item.new(variant: :outline)) do %>
#     <%= render(UI::Item::Media.new(variant: :icon)) { render(UI::Icon.new(name: "globe")) } %>
#     <%= render(UI::Item::Content.new) do %>
#       <%= render(UI::Item::Title.new) { "Domain" } %>
#       <%= render(UI::Item::Description.new) { "Where your site is served from." } %>
#     <% end %>
#     <%= render(UI::Item::Actions.new) { render(UI::Button.new(size: :sm)) { "Edit" } } %>
#   <% end %>
#
# `variant:` is `:default` (no frame) or `:outline` (a border); `size:` is
# `:default` or `:sm`. A row that goes somewhere takes
# `href:` and becomes a link, with the hover and focus states of one; `tag:`
# sets any other element. An address that is not http, https, mailto, a path or
# an anchor makes no link.
class UI::Item < UI::Base
  include UI::Base::SafeHref

  VARIANTS = %i[default outline].freeze
  SIZES = %i[default sm].freeze

  variants(
    base: "group/item flex w-full min-w-0 flex-wrap items-center rounded-md border border-transparent " \
          "text-sm transition-colors",
    variants: {
      variant: {
        default: "",
        outline: "border-border"
      },
      size: {
        default: "gap-4 p-4",
        sm:      "gap-2.5 px-4 py-3"
      }
    },
    defaults: { variant: :default, size: :default }
  )

  def initialize(variant: :default, size: :default, tag: :div, href: nil, class: nil, **html_attrs)
    @variant    = VARIANTS.include?(variant&.to_sym) ? variant.to_sym : :default
    @size       = SIZES.include?(size&.to_sym) ? size.to_sym : :default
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
              class: cn(variant_classes(variant: @variant, size: @size),
                        ("cursor-pointer hover:bg-accent/50 #{UI::Base::FOCUS_RING}" if interactive?), @user_class),
              data: { slot: "item", variant: @variant, size: @size, **(@html_attrs[:data] || {}) } }
    attrs[:href] = @href if @href
    attrs[:type] = @html_attrs.fetch(:type, "button") if @tag == :button
    attrs
  end

  def call
    content_tag(@tag, content, **root_attrs)
  end
end
