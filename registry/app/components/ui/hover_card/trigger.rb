# frozen_string_literal: true

# What the card is about: usually a link. It's a wrapper, so whatever takes
# focus inside it (the link) is what opens the card from the keyboard.
class UI::HoverCard::Trigger < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def set_hover_card_context(hover_card)
    @hover_card = hover_card
    @id = @html_attrs[:id] || "ui-hover-card-trigger-#{hover_card.id}"
  end

  def html_options
    opts = @html_attrs.dup
    opts[:id] = @id
    opts[:class] = cn(@user_class)
    opts[:"data-ui--hover-card-target"] = "trigger"
    opts
  end
end
