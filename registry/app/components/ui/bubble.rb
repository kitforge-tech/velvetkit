# frozen_string_literal: true

# The surface of one chat message, with the parts around it: its content,
# reactions, and a group for bubbles that follow one another. It holds no
# avatar, name or time. Those belong to UI::Message.
#
#   <%= render(UI::Bubble.new(variant: :muted)) do |bubble| %>
#     <% bubble.with_content { "I checked the registry output." } %>
#     <% bubble.with_reactions(label: "1 thumbs up") { "👍" } %>
#   <% end %>
#
# The parts also work as children, which is how a link or a button bubble is
# written: `render(UI::Bubble::Content.new(tag: :button)) { "Click here" }`
# inside the bubble.
#
# `variant:` is `:default` (solid primary, usually the person typing),
# `:secondary` (neutral), `:muted` (lower emphasis), `:tinted` (a primary
# tint), `:outline`, `:ghost` (no frame, for the agent's text) or
# `:destructive` (a failed message). Don't rely on colour alone: keep the
# error in the text of a destructive bubble.
#
# `align: :end` pushes the bubble to the end of its row, and mirrors with the
# text direction. In a chat, set alignment on UI::Message and let the bubbles
# inside it follow; set it here for a bubble that stands alone or sits in a
# UI::Bubble::Group.
class UI::Bubble < UI::Base
  VARIANTS = %i[default secondary muted tinted outline ghost destructive].freeze

  variants(
    base: "group/bubble relative flex w-fit max-w-full min-w-0 flex-col",
    variants: {
      align: {
        start: "me-auto",
        end:   "ms-auto"
      }
    },
    defaults: { align: :start }
  )

  renders_one :bubble_content, UI::Bubble::Content
  renders_one :reactions, UI::Bubble::Reactions

  alias_method :with_content, :with_bubble_content

  def initialize(variant: :default, align: :start, class: nil, **html_attrs)
    @variant    = VARIANTS.include?(variant&.to_sym) ? variant.to_sym : :default
    @align      = align&.to_sym == :end ? :end : :start
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn(variant_classes(align: @align), @user_class),
      data: { slot: "bubble", variant: @variant, align: @align, **(@html_attrs[:data] || {}) } }
  end
end
