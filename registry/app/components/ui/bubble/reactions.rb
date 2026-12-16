# frozen_string_literal: true

# A row of reactions that overlaps one edge of a UI::Bubble. Give the row a
# larger gap from the next message so the overlap doesn't touch it.
#
# A screen reader reads each emoji by itself, so pass `label:` with a plain
# summary ("2 thumbs up"). The row then becomes one image with that label.
# Reactions you can click should be buttons with their own `aria-label`; leave
# `label:` out for those.
class UI::Bubble::Reactions < UI::Base
  CLASSES = "absolute z-10 flex items-center gap-1 rounded-full bg-background px-1.5 py-0.5 text-xs " \
            "text-foreground shadow-xs ring-1 ring-border"

  variants(
    base: CLASSES,
    variants: {
      side: {
        top:    "top-0 -translate-y-1/2",
        bottom: "bottom-0 translate-y-1/2"
      },
      align: {
        start: "start-2",
        end:   "end-2"
      }
    },
    defaults: { side: :bottom, align: :end }
  )

  def initialize(side: :bottom, align: :end, label: nil, class: nil, **html_attrs)
    @side       = side&.to_sym == :top ? :top : :bottom
    @align      = align&.to_sym == :start ? :start : :end
    @label      = label
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    attrs = { **@html_attrs, class: cn(variant_classes(side: @side, align: @align), @user_class),
              data: { slot: "bubble-reactions", side: @side, **(@html_attrs[:data] || {}) } }
    attrs.merge!(role: "img", aria: { label: @label }) if @label
    attrs
  end
end
