# frozen_string_literal: true

# UI::HoverCard — a card of extra detail that opens when someone hovers or
# focuses a link, such as a profile under a @mention or a preview under a
# reference. Unlike UI::Tooltip, the pointer can move onto the card, and it
# stays open while the pointer is on it, so it can hold links and buttons.
# Unlike UI::Popover, nothing has to be clicked.
#
#   <%= render(UI::HoverCard.new) do |card| %>
#     <% card.with_trigger { link_to "@maya", user_path(maya) } %>
#     <% card.with_content(side: :bottom, align: :start) do %>
#       …name, bio, follower count…
#     <% end %>
#   <% end %>
#
# It opens after `open_delay:` ms (700) and closes `close_delay:` ms (300)
# after the pointer and focus have both left, so a pointer crossing the gap to
# the card doesn't close it. Focus opens it too, and Escape closes it. Touch
# screens don't open it, because a tap follows the link: keep anything the page
# needs in the page itself, and use the card for extras.
#
# The card holds block markup, which a browser won't keep inside a <p>: it
# closes the paragraph and drops the card. Put the card in a <div> instead.
class UI::HoverCard < UI::Base
  # It sits in a sentence, so its template must not add a space after it.
  strip_trailing_whitespace

  renders_one :trigger, ->(**opts) {
    UI::HoverCard::Trigger.new(**opts).tap { |t| t.set_hover_card_context(self) }
  }
  renders_one :hover_card_content, ->(**opts) {
    UI::HoverCard::Content.new(**opts).tap { |c| c.set_hover_card_context(self) }
  }
  # `with_content` reads better than `with_hover_card_content`.
  alias_method :with_content, :with_hover_card_content

  ACTIONS = "pointerenter->ui--hover-card#enter pointerleave->ui--hover-card#leave " \
            "focusin->ui--hover-card#enter focusout->ui--hover-card#leave keydown.esc->ui--hover-card#escape"

  def initialize(open_delay: 700, close_delay: 300, class: nil, **html_attrs)
    @open_delay  = open_delay.to_i
    @close_delay = close_delay.to_i
    @user_class  = binding.local_variable_get(:class)
    @html_attrs  = html_attrs
    @id = @html_attrs[:id] || "ui-hover-card-#{SecureRandom.hex(4)}"
  end

  attr_reader :id

  def root_classes
    cn("inline-block", @user_class)
  end

  # Hover and focus are heard on the whole root, so the card counts as part of
  # the trigger: moving from one to the other never leaves it.
  def root_data
    data = @html_attrs[:data] || {}
    { slot: "hover-card", controller: "ui--hover-card",
      "ui--hover-card-open-delay-value": @open_delay,
      "ui--hover-card-close-delay-value": @close_delay }
      .merge(data.except(:action), action: [ ACTIONS, data[:action] ].compact.join(" "))
  end
end
