# frozen_string_literal: true

# The icon or picture at the start of a row. `variant: :icon` puts an icon in a
# small framed square, and `:default` leaves the media as it is, for an avatar.
class UI::Item::Media < UI::Base
  VARIANTS = %i[default icon].freeze

  variants(
    base: "flex shrink-0 items-center justify-center gap-2 [&_svg]:pointer-events-none",
    variants: {
      variant: {
        default: "",
        icon:    "size-8 rounded-sm border bg-muted [&_svg:not([class*='size-'])]:size-4"
      }
    },
    defaults: { variant: :default }
  )

  def initialize(variant: :default, class: nil, **html_attrs)
    @variant    = VARIANTS.include?(variant&.to_sym) ? variant.to_sym : :default
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn(variant_classes(variant: @variant), @user_class),
      data: { slot: "item-media", variant: @variant, **(@html_attrs[:data] || {}) } }
  end
end
