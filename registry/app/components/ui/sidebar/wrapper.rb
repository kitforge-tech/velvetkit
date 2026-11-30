# frozen_string_literal: true

# Holds the sidebar and the page beside it, and the Stimulus controller that
# collapses and opens it.
#
# Two layouts:
#
# - Without a `header`, the sidebar runs the full height of the window and the
#   page's own header goes at the top of `UI::Sidebar::Inset`.
# - With one, the header stretches across the top, sidebar and page below it:
#
#     <%= render(UI::Sidebar::Wrapper.new(header_height: "3.5rem")) do |wrapper| %>
#       <% wrapper.with_header(class: "gap-2 px-4") do %>…logo, search, avatar…<% end %>
#       <%= render(UI::Sidebar.new(id: "app-sidebar")) do |sidebar| %>…<% end %>
#       <%= render(UI::Sidebar::Inset.new) do %>…<% end %>
#     <% end %>
#
#   The header sticks to the top, and the sidebar sticks just under it, as tall
#   as what's left of the window. `header_height:` is the one place that height
#   is written; it's `--header-height` to anything inside.
#
# `sidebar_width:` widens the sidebar, say for an icon rail with a second
# sidebar beside it (see `nested:` on UI::Sidebar).
class UI::Sidebar::Wrapper < UI::Base
  SIDEBAR_WIDTH = "16rem"
  SIDEBAR_WIDTH_MOBILE = "18rem"
  SIDEBAR_WIDTH_ICON = "3rem"
  HEADER_HEIGHT = "3.5rem"

  # Written out in full so Tailwind's source scanner can see each class literally;
  # an interpolated "min-h-#{...}" is invisible to it and never gets generated.
  MIN_HEIGHTS = {
    svh: "min-h-svh",
    dvh: "min-h-dvh",
    lvh: "min-h-lvh",
    screen: "min-h-screen",
    full: "min-h-full",
    none: nil
  }.freeze

  renders_one :header, lambda { |**system_args, &block|
    system_args[:data] = (system_args[:data] || {}).merge(slot: "sidebar-wrapper-header")
    # The sidebar's surface and border, so header and sidebar read as one
    # frame around the page, in a dark theme as much as a light one.
    system_args[:class] = cn(
      "bg-sidebar text-sidebar-foreground border-sidebar-border sticky top-0 z-20 flex h-(--header-height) w-full shrink-0 items-center border-b",
      system_args[:class]
    )
    content_tag(:header, **system_args, &block)
  }

  def initialize(min_height: :svh, header_height: HEADER_HEIGHT, sidebar_width: SIDEBAR_WIDTH, **system_args)
    unless MIN_HEIGHTS.key?(min_height)
      raise ArgumentError, "min_height must be one of #{MIN_HEIGHTS.keys.join(', ')} (got #{min_height.inspect})"
    end

    @min_height = min_height
    @header_height = header_height
    @sidebar_width = sidebar_width
    @system_args = system_args
  end

  def before_render
    @system_args[:data] = (@system_args[:data] || {}).merge(slot: "sidebar-wrapper", controller: "ui--sidebar")

    # Without a header there's nothing above the sidebar, so its offset is 0.
    vars = "--sidebar-width: #{@sidebar_width}; --sidebar-width-mobile: #{SIDEBAR_WIDTH_MOBILE}; " \
           "--sidebar-width-icon: #{SIDEBAR_WIDTH_ICON}; --header-height: #{header? ? @header_height : '0px'}"
    @system_args[:style] = [ vars, @system_args[:style] ].compact.join("; ")

    @system_args[:class] = cn(
      "group/sidebar-wrapper has-data-[variant=inset]:bg-sidebar flex w-full",
      ("flex-col" if header?),
      MIN_HEIGHTS[@min_height],
      @system_args[:class]
    )
  end
end
