# frozen_string_literal: true

# The icon or picture at the start of an attachment. `variant: :icon` puts an
# icon (or a UI::Spinner while it uploads) in a small square; `:image` crops a
# picture to fill it. Give the picture real `alt` text, or an empty one when
# the title already names the file.
class UI::Attachment::Media < UI::Base
  VARIANTS = %i[icon image].freeze

  variants(
    base: "flex size-9 shrink-0 items-center justify-center rounded-md " \
          "group-data-[size=sm]/attachment:size-7 group-data-[state=error]/attachment:text-destructive",
    variants: {
      variant: {
        icon:  "bg-muted text-muted-foreground [&_svg:not([class*='size-'])]:size-4",
        image: "overflow-hidden [&_img]:size-full [&_img]:object-cover"
      }
    },
    defaults: { variant: :icon }
  )

  def initialize(variant: :icon, class: nil, **html_attrs)
    @variant    = VARIANTS.include?(variant&.to_sym) ? variant.to_sym : :icon
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs, class: cn(variant_classes(variant: @variant), @user_class),
                     data: { slot: "attachment-media", variant: @variant, **(@html_attrs[:data] || {}) })
  end
end
