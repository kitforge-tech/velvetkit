# frozen_string_literal: true

class UI::HoverCardPreview < ViewComponent::Preview
  # @label Playground
  # @param side select { choices: [top, right, bottom, left] }
  # @param align select { choices: [start, center, end] }
  # @param open_delay number
  # @param close_delay number
  def playground(side: :bottom, align: :center, open_delay: 700, close_delay: 300)
    render(UI::HoverCard.new(open_delay: open_delay, close_delay: close_delay, class: "m-24")) do |card|
      card.with_trigger { tag.a("@maya", href: "#", class: "text-sm font-medium text-primary underline-offset-4 hover:underline") }
      card.with_content(side: side.to_sym, align: align.to_sym) do
        tag.div("Maya Rao", class: "font-semibold") + tag.p("Product designer. Joined March 2024.", class: "mt-1 text-muted-foreground")
      end
    end
  end

  # @label Profile Mention
  def profile_mention; render_with_template; end

  # @label Positions
  def positions; render_with_template; end

  # @label Card With Actions
  def card_with_actions; render_with_template; end
end
