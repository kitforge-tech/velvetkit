# frozen_string_literal: true

require "uri"

# A source in the middle of a sentence. It shows as a small chip with the name
# of the site, and opens a card on hover or focus with the title, a short
# description, an optional quote and the address.
#
#   <div class="text-sm leading-relaxed">
#     Spring Camp starts on 14 March
#     <%= render(UI::InlineCitation.new(url: "https://example.org/camp", title: "Spring Camp 2027",
#                                       description: "Dates, places and how to sign up.")) %>.
#   </div>
#
# The chip is a real link to the source and opens it in a new tab, so it works
# without the card and on a touch screen, where the card does not open. Say
# "opens in a new tab" to a screen reader: it is added for you.
#
# Only an http or https address makes a link. The address often comes from a
# model, so anything else (such as `javascript:`) draws the chip as plain text.
#
# The card holds block markup, which a browser will not keep inside a <p>: write
# the sentence in a <div>, as above. For several sources on one claim, put one
# chip after another.
class UI::InlineCitation < UI::Base
  # No space between the chip and the full stop after it.
  strip_trailing_whitespace

  include UI::Base::SafeHref

  CHIP = "mx-0.5 inline-flex h-5 max-w-full items-center rounded-md bg-secondary px-1.5 align-baseline text-xs font-medium " \
         "text-secondary-foreground transition-colors hover:bg-secondary/80 #{UI::Base::FOCUS_RING}"

  def initialize(url:, title: nil, description: nil, quote: nil, class: nil, **html_attrs)
    @url         = url.to_s
    @href        = safe_href(url)
    @title       = title
    @description = description
    @quote       = quote
    @user_class  = binding.local_variable_get(:class)
    @html_attrs  = without_href(html_attrs)
  end

  def uri
    @uri ||= begin
      parsed = URI.parse(@href.to_s)
      # A source is a page on the web, so a path or a mailto address is not one.
      parsed if parsed.is_a?(URI::HTTP) && parsed.host.present?
    rescue URI::InvalidURIError
      nil
    end
  end

  def linkable? = !uri.nil?

  # "www.example.org" shows as "example.org"; an address that is not a link
  # shows as typed.
  def host
    linkable? ? uri.host.delete_prefix("www.") : @url
  end

  def heading = @title.presence || host

  def chip_classes = cn(CHIP, @user_class)

  def chip_attrs
    { class: chip_classes, data: { slot: "inline-citation", **(@html_attrs[:data] || {}) } }
  end
end
