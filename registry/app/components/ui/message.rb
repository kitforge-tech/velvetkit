# frozen_string_literal: true

# One turn in a chat: the person's message, or the agent's reply with its
# actions. A thread of turns is the chat's job.
#
#   <%= render(UI::Message.new(align: :end)) do |message| %>
#     <% message.with_content do %>
#       <%= render(UI::Bubble.new(variant: :muted, align: :end)) { |b| b.with_content { "How do I add a settings dialog?" } } %>
#     <% end %>
#   <% end %>
#
#   <%= render(UI::Message.new) do |message| %>
#     <% message.with_content do |content| %>
#       <p>Install Dialog, then open it from the gear button.</p>
#       <% content.with_footer { render(UI::Button.new(variant: :ghost, size: :icon_sm, aria: { label: "Copy" })) { "…" } } %>
#     <% end %>
#   <% end %>
#
# `align: :end` puts the turn at the end of the row, with its parts reversed,
# and mirrors with the text direction. It is the person's turn. `role: :user`
# is the same thing, and `role: :assistant` the default. The footer follows the
# alignment, so the actions on the person's turn sit at the end too.
#
# A Message draws no bubble: put a UI::Bubble in the content for a bubble, or
# plain text and markup for the agent's reply. `with_avatar(src:, alt:,
# fallback:)` adds an avatar beside the content, using UI::Avatar's picture
# and initials.
#
# Actions go in the footer as ghost icon buttons, each with an `aria-label`
# (and a tooltip). A toggle such as "Good response" sets `aria-pressed`.
class UI::Message < UI::Base
  variants(
    base: "group/message flex w-full min-w-0 items-start gap-3",
    variants: {
      align: {
        start: "flex-row",
        end:   "flex-row-reverse"
      }
    },
    defaults: { align: :start }
  )

  renders_one :avatar, lambda { |src: nil, alt: nil, fallback: nil, size: :md, **opts|
    render(UI::Avatar.new(size: size, alt: alt, **opts)) do |avatar|
      avatar.with_image(src: src, alt: alt.to_s) if src.present?
      avatar.with_fallback { fallback } if fallback.present?
    end
  }
  renders_one :message_content, UI::Message::Content

  alias_method :with_content, :with_message_content

  def initialize(align: nil, role: nil, class: nil, **html_attrs)
    @role       = role&.to_sym
    @align      = (align || (@role == :user ? :end : :start)).to_sym == :end ? :end : :start
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn(variant_classes(align: @align), @user_class),
      data: { slot: "message", align: @align, **(@role ? { role: @role } : {}), **(@html_attrs[:data] || {}) } }
  end
end
