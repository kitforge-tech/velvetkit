# frozen_string_literal: true

# UI::ScrollArea — a box that scrolls its content, with a slim scrollbar in the
# kit's colours. It is the browser's own scrolling, so touch, wheel, trackpad
# momentum, find in page and keyboard scrolling all work as usual; only the
# scrollbar is restyled. Give it a size with a class, since a box with no
# height or width has nothing to scroll.
#
#   <%= render(UI::ScrollArea.new(class: "h-72 w-64 rounded-md border")) do %>…<% end %>
#   <%= render(UI::ScrollArea.new(orientation: :horizontal, label: "Photos", class: "w-full")) do %>…<% end %>
#   <%= render(UI::ScrollArea.new(scrollbar: :hover, class: "max-h-96")) do %>…<% end %>
#
# `orientation:` is `:vertical` (the default), `:horizontal` or `:both`.
# `scrollbar:` is `:auto` (a slim bar), `:hover` (the bar shows while the
# pointer or focus is in the box) or `:hidden` (scrolling still works, with
# nothing drawn; use it only when something else shows there is more).
#
# A scrolling box with nothing to focus inside it can't be scrolled from the
# keyboard in every browser, so it is made a focusable region with a name
# (`label:`, "Scrollable content" unless you set one), and arrow keys, Space
# and Page Down work once it has focus. When what's inside has links or buttons
# of its own, set `focusable: false`: tabbing through them scrolls the box.
class UI::ScrollArea < UI::Base
  ORIENTATIONS = {
    vertical:   "overflow-y-auto overflow-x-hidden",
    horizontal: "overflow-x-auto overflow-y-hidden",
    both:       "overflow-auto"
  }.freeze

  # The thumb colour is one variable, so each mode only says when it shows.
  # Standard scrollbar properties: Chrome 121, Firefox and Safari 18.2. The
  # classes are written out whole, since Tailwind finds classes by reading this
  # file and can't see ones built from pieces.
  SCROLLBARS = {
    auto:   "[scrollbar-width:thin] [scrollbar-color:var(--thumb)_transparent] " \
            "[--thumb:color-mix(in_oklab,var(--muted-foreground)_35%,transparent)] " \
            "hover:[--thumb:color-mix(in_oklab,var(--muted-foreground)_60%,transparent)]",
    hover:  "[scrollbar-width:thin] [scrollbar-color:var(--thumb)_transparent] [--thumb:transparent] " \
            "hover:[--thumb:color-mix(in_oklab,var(--muted-foreground)_45%,transparent)] " \
            "focus-within:[--thumb:color-mix(in_oklab,var(--muted-foreground)_45%,transparent)]",
    hidden: "[scrollbar-width:none] [&::-webkit-scrollbar]:hidden"
  }.freeze

  variants(
    base: "relative rounded-sm #{UI::Base::FOCUS_RING}",
    variants: {
      orientation: ORIENTATIONS,
      scrollbar: SCROLLBARS
    },
    defaults: { orientation: :vertical, scrollbar: :auto }
  )

  def initialize(orientation: :vertical, scrollbar: :auto, label: nil, focusable: true, class: nil, **html_attrs)
    @orientation = ORIENTATIONS.key?(orientation.to_sym) ? orientation.to_sym : :vertical
    @scrollbar   = SCROLLBARS.key?(scrollbar.to_sym) ? scrollbar.to_sym : :auto
    @label       = label
    @focusable   = focusable
    @user_class  = binding.local_variable_get(:class)
    @html_attrs  = html_attrs
  end

  def focusable? = @focusable

  def classes
    cn(variant_classes(orientation: @orientation, scrollbar: @scrollbar), @user_class)
  end

  def html_options
    opts = @html_attrs.dup
    opts[:class] = classes
    opts[:data] = { slot: "scroll-area", orientation: @orientation, scrollbar: @scrollbar }.merge(opts[:data] || {})
    if focusable?
      opts[:role] = "region"
      opts[:tabindex] = 0
      opts[:"aria-label"] = @label.presence || t("ui.scroll_area.label", default: "Scrollable content")
    elsif @label.present?
      opts[:"aria-label"] = @label
    end
    opts
  end
end
