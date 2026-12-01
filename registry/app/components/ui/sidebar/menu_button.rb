# frozen_string_literal: true

# A link in the sidebar. `active: true` marks the page being shown, for screen
# readers too (aria-current="page").
#
# `shape:` is :default, a compact row with a bar at the sidebar's edge for the
# current page; :block, a taller row whose current page is filled in as a
# rounded block, with no bar; :pill, the same filled in edge to edge and
# rounded at both ends; or :icon, the icon alone in a square, filled in
# for the current page, for a rail of sections (`nested: :rail` on UI::Sidebar).
# An :icon button's text is its name for screen readers, clipped out of sight,
# and shows as a tooltip; with no panel beside the rail, it shows beside the
# icon instead.
#
# `section:` in place of a path makes it a button that shows that section's
# panel (`nested: :panel, section:` on UI::Sidebar) beside the rail, at once,
# with no page to load:
#
#   <% item.with_menu_button(section: "projects", shape: :icon, active: true) do %>
#     <%= render(UI::Icon.new(name: "folder-kanban")) %><span>Projects</span>
#   <% end %>
#
# `tooltip:` gives any shape a tooltip; an :icon button takes it from its text
# when left out.
class UI::Sidebar::MenuButton < UI::Base
  SHAPES = {
    default: "h-8 rounded-md p-2 data-[active=true]:bg-sidebar-primary/10",
    block: "h-9 gap-3 rounded-lg px-3 data-[active=true]:bg-sidebar-primary/15",
    pill: "h-10 gap-3 rounded-full px-4 data-[active=true]:bg-sidebar-primary/15 group-data-[collapsible=icon]:rounded-full!",
    # A square with the icon centred and the name clipped beside it. With no
    # panel beside the rail the button widens to show the name, and the width
    # transition does the rest, open or collapsed.
    icon: "size-8 shrink-0 justify-start gap-2 rounded-md px-2 data-[active=true]:bg-sidebar-primary/15 group-[:has([data-nested=rail]):not(:has([data-nested=panel]:not([hidden])))]:w-full"
  }.freeze

  # rubocop:disable Lint/UnusedMethodArgument
  def initialize(path = nil, active: false, current: nil, shape: :default, section: nil, tooltip: nil, icon: nil, **system_args)
    # rubocop:enable Lint/UnusedMethodArgument
    @path = path
    @section = section&.to_s
    @is_active = active
    @tooltip = tooltip
    @shape = SHAPES.key?(shape.to_sym) ? shape.to_sym : :default
    @system_args = system_args

    @system_args[:data] ||= {}
    @system_args[:data][:slot] = "sidebar-menu-button"
    @system_args[:data][:sidebar] = "menu-button"
    @system_args[:data][:active] = @is_active.to_s
    @system_args[:data][:shape] = @shape

    if section?
      # Opens its panel, and says which one and whether it's showing.
      @system_args[:type] = "button"
      @system_args[:data][:section] = @section
      @system_args[:data][:action] = "ui--sidebar#showSection"
      @system_args[:data][:"ui--sidebar-section-param"] = @section
      @system_args[:aria] = (@system_args[:aria] || {}).merge(controls: UI::Sidebar.section_id(@section), expanded: @is_active.to_s)
    end

    # An explicit `current:` always wins; an active link falls back to "page"
    # so assistive tech announces it without the caller repeating themselves.
    aria_current = current || ("page" if @is_active && !section?)
    if aria_current
      @system_args[:aria] = (@system_args[:aria] || {}).merge(current: aria_current)
    end

    @system_args[:class] = cn(
      "peer/menu-button flex w-full items-center gap-2 overflow-hidden text-left text-sm outline-hidden ring-sidebar-ring " \
      "transition-[width,height,padding] hover:bg-sidebar-accent hover:text-sidebar-accent-foreground focus:ring-2 " \
      "active:bg-sidebar-accent active:text-sidebar-accent-foreground disabled:pointer-events-none disabled:opacity-50 " \
      "group-has-data-[sidebar=menu-action]/menu-item:pe-8 aria-disabled:pointer-events-none aria-disabled:opacity-50 " \
      "data-[active=true]:font-semibold data-[active=true]:text-sidebar-primary data-[active=true]:[&>svg]:stroke-current " \
      "group-data-[collapsible=icon]:size-8! group-data-[collapsible=icon]:p-2! [&>span:last-child]:truncate [&>svg]:size-4 [&>svg]:shrink-0",
      SHAPES[@shape],
      @system_args[:class]
    )
  end

  def section? = @section.present?

  # An :icon button's tooltip is its own text unless told otherwise.
  def tooltip_text
    return @tooltip if @tooltip.present?

    Nokogiri::HTML5.fragment(content.to_s).text.squish.presence if @shape == :icon
  end
end
