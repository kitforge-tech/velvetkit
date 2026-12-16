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
# `variant:` is `:default` (no frame), `:outline` (a border) or `:muted` (a
# tint); `size:` is `:default`, `:sm` or `:xs`. A row that goes somewhere takes
# `href:` and becomes a link, with the hover and focus states of one; `tag:`
# sets any other element. Group rows with UI::Item::Group, and put a header or
# footer across the top or bottom of a row with UI::Item::Header and Footer.
class UI::Item < UI::Base
  VARIANTS = %i[default outline muted].freeze
  SIZES = %i[default sm xs].freeze

  variants(
    base: "group/item flex w-full min-w-0 flex-wrap items-center rounded-md border border-transparent " \
          "text-sm transition-colors",
    variants: {
      variant: {
        default: "",
        outline: "border-border",
        muted:   "bg-muted/50"
      },
      size: {
        default: "gap-4 p-4",
        sm:      "gap-2.5 px-4 py-3",
        xs:      "gap-2 px-3 py-2"
      }
    },
    defaults: { variant: :default, size: :default }
  )

  def initialize(variant: :default, size: :default, tag: :div, href: nil, class: nil, **html_attrs)
    @variant    = VARIANTS.include?(variant&.to_sym) ? variant.to_sym : :default
    @size       = SIZES.include?(size&.to_sym) ? size.to_sym : :default
    @tag        = href ? :a : (tag || :div).to_sym
    @href       = href
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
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
