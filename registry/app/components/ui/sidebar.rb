# frozen_string_literal: true

# An app's sidebar: a header, groups of links, and a footer, beside the page's
# content (`UI::Sidebar::Inset`), both inside a `UI::Sidebar::Wrapper`.
#
#   <%= render(UI::Sidebar::Wrapper.new) do %>
#     <%= render(UI::Sidebar.new(id: "app-sidebar", collapsible: :icon)) do |sidebar| %>
#       <% sidebar.with_sidebar_content do |content| %>
#         <% content.with_sidebar_group do |group| %>
#           <% group.with_menu do |menu| %>
#             <% menu.with_menu_item do |item| %>
#               <% item.with_menu_button(photos_path, active: true, shape: :pill) do %>…<% end %>
#             <% end %>
#           <% end %>
#         <% end %>
#       <% end %>
#     <% end %>
#     <%= render(UI::Sidebar::Inset.new) do %>
#       <%= render(UI::Sidebar::Trigger.new(sidebar_id: "app-sidebar")) %> …
#     <% end %>
#   <% end %>
#
# `collapsible:` says what the trigger does on a wide screen: :icon shrinks the
# sidebar to its icons, :offcanvas slides it away, and :none keeps it open.
# `state:` is whether it starts :expanded or :collapsed. Left out, it's what the
# reader last chose, kept in a cookie so the page is drawn that way from the
# start rather than changing once it loads.
#
# On a phone the sidebar is a drawer over the page, closed until the trigger
# opens it, whatever `collapsible:` says. Escape, the backdrop, or following a
# link closes it.
#
# The sidebar sticks to the top of the window and is as tall as it, or as the
# wrapper when that's shorter. Under a wrapper's `header` it sticks just below
# the header instead, as tall as what's left (see UI::Sidebar::Wrapper).
#
# An icon rail with a second sidebar beside it, the rail switching between
# sections and the second listing the pages of the current one, is two
# `nested:` sidebars inside an outer one:
#
#   <%= render(UI::Sidebar::Wrapper.new(sidebar_width: "20rem")) do %>
#     <%= render(UI::Sidebar.new(id: "app-sidebar", collapsible: :icon)) do %>
#       <%= render(UI::Sidebar.new(nested: :rail)) do |rail| %>
#         …menu buttons with `shape: :icon, section: "projects"`…
#       <% end %>
#       <%= render(UI::Sidebar.new(nested: :panel, section: "projects", active: true)) do |panel| %>…<% end %>
#       <%= render(UI::Sidebar.new(nested: :panel, section: "inbox")) do |panel| %>…<% end %>
#     <% end %>
#     <%= render(UI::Sidebar::Inset.new) do %>…<% end %>
#   <% end %>
#
# A panel for each section, the `active:` one showing; a rail button with
# `section:` shows its panel in the browser, no page to load, and opens the
# sidebar first if it was collapsed. One panel with no `section:` is the
# same, without the switching: its links are the pages of the section the
# server says you're in.
#
# A rail button with a path in place of `section:` is a link to a page of its
# own, with no panel. On such a page no panel is `active:`, and the rail is
# the whole sidebar, like any sidebar: open, its buttons show their names, and
# the trigger collapses it to the icons.
#
# The outer one is the drawer on a phone, and what collapses: to the rail with
# `collapsible: :icon`, the panel hidden. A nested sidebar is a plain column
# with the same header, content and footer slots.
class UI::Sidebar < UI::Base
  COLLAPSIBLE = %i[icon offcanvas none].freeze
  STATES = %i[expanded collapsed].freeze
  NESTED = %i[rail panel].freeze

  renders_one :sidebar_header, UI::Sidebar::Header
  renders_one :sidebar_content, UI::Sidebar::Content
  renders_one :sidebar_footer, UI::Sidebar::Footer

  def initialize(collapsible: :icon, variant: :sidebar, side: :left, state: nil, nested: nil, section: nil, active: false,
                 **system_args)
    @nested = NESTED.include?(nested&.to_sym) ? nested.to_sym : nil
    @section = section&.to_s.presence
    @active = active
    @collapsible = COLLAPSIBLE.include?(collapsible.to_sym) ? collapsible.to_sym : :icon
    @variant = variant
    @side = side
    @state = state&.to_sym
    @system_args = system_args
  end

  # The cookie the controller writes the reader's choice to, one per sidebar.
  def self.cookie_name(id) = "ui_sidebar_#{id.presence || 'state'}".tr("-", "_")

  # The id of a section's panel, which its rail button points aria-controls at.
  def self.section_id(section) = "sidebar-section-#{section}".parameterize

  def nested? = !@nested.nil?

  def before_render
    return nested_before_render if nested?

    @system_args[:data] = (@system_args[:data] || {}).merge(
      slot: "sidebar", variant: @variant, side: @side, state: state,
      # What the sidebar is doing now: "icon" or "offcanvas" while collapsed,
      # empty while open. The styles hang off this.
      collapsible: (state == :collapsed ? @collapsible : ""),
      collapsible_mode: @collapsible,
      "ui--sidebar-target": "sidebar",
      cookie: self.class.cookie_name(@system_args[:id])
    )
    @system_args[:class] = cn(
      "group peer shrink-0 text-sidebar-foreground w-0 md:w-(--sidebar-width) md:transition-[width] md:duration-200 md:ease-linear",
      "md:data-[collapsible=icon]:w-(--sidebar-width-icon) md:data-[collapsible=offcanvas]:w-0 data-[side=right]:order-last",
      # The floating and inset sidebars pad their panel, so their icons need that much more room.
      "md:data-[variant=floating]:data-[collapsible=icon]:w-[calc(var(--sidebar-width-icon)+1rem)]",
      "md:data-[variant=inset]:data-[collapsible=icon]:w-[calc(var(--sidebar-width-icon)+1rem)]",
      @system_args[:class]
    )
  end

  # A column inside the outer sidebar. The rail is as wide as the collapsed
  # sidebar, so it's all that's left showing once that collapses; the panel
  # takes the rest of the width and hides then, out of the tab order too.
  def nested_before_render
    @system_args[:data] = (@system_args[:data] || {}).merge(slot: "sidebar", nested: @nested)
    if @section
      @system_args[:id] ||= self.class.section_id(@section)
      @system_args[:data][:section] = @section
      @system_args[:hidden] = true unless @active
    end
    @system_args[:class] = cn(
      "bg-sidebar text-sidebar-foreground flex h-full min-h-0 flex-col overflow-hidden",
      (if @nested == :rail
         # With no panel showing the rail is the whole sidebar and its buttons
         # show their names (see UI::Sidebar::MenuButton). Its width moves
         # with the rest, so a panel opening or closing slides.
         "w-(--sidebar-width-icon) shrink-0 border-e border-sidebar-border transition-[width] duration-200 ease-linear " \
         "motion-reduce:transition-none group-[:has([data-nested=rail]):not(:has([data-nested=panel]:not([hidden])))]:w-full group-[:has([data-nested=rail]):not(:has([data-nested=panel]:not([hidden])))]:border-e-0"
       else
         # Its own width on a wide screen, so collapsing slides it out, clipped
         # rather than squeezed, and fades it; invisible at the end keeps
         # its links out of the tab order.
         "min-w-0 flex-1 md:w-[calc(var(--sidebar-width)-var(--sidebar-width-icon))] md:flex-none md:shrink-0 " \
         "transition-[opacity,visibility] duration-200 motion-reduce:transition-none " \
         "md:group-data-[collapsible=icon]:invisible md:group-data-[collapsible=icon]:opacity-0"
       end),
      @system_args[:class]
    )
  end

  def state
    return :collapsed if @collapsible != :none && @state == :collapsed
    return :expanded if @state || @collapsible == :none

    saved = helpers.request&.cookies&.[](self.class.cookie_name(@system_args[:id]))
    saved == "collapsed" ? :collapsed : :expanded
  rescue NoMethodError
    :expanded
  end

  # A drawer on a phone, beside the content from `md` up.
  def container_classes
    cn(
      "fixed inset-y-0 start-0 z-50 flex w-(--sidebar-width-mobile) max-w-[85vw] invisible",
      "-translate-x-full rtl:translate-x-full group-data-[side=right]:start-auto group-data-[side=right]:end-0",
      "group-data-[side=right]:translate-x-full transition-[translate,visibility] duration-200 ease-out",
      "group-data-[mobile=open]:visible group-data-[mobile=open]:translate-x-0 motion-reduce:transition-none",
      # Below the wrapper's header, when there is one; --header-height is 0 otherwise.
      "md:visible md:sticky md:top-(--header-height) md:z-10 md:h-[calc(100svh-var(--header-height))] md:max-h-full",
      "md:w-(--sidebar-width) md:translate-x-0",
      "md:transition-[width,translate] md:group-data-[collapsible=icon]:w-(--sidebar-width-icon)",
      "md:group-data-[variant=floating]:group-data-[collapsible=icon]:w-[calc(var(--sidebar-width-icon)+1rem)]",
      "md:group-data-[variant=inset]:group-data-[collapsible=icon]:w-[calc(var(--sidebar-width-icon)+1rem)]",
      "md:group-data-[collapsible=offcanvas]:-translate-x-full md:group-data-[collapsible=offcanvas]:invisible!",
      "md:group-data-[side=left]:border-e md:group-data-[side=right]:border-s",
      "md:group-data-[variant=floating]:border-0 md:group-data-[variant=inset]:border-0",
      "md:group-data-[variant=floating]:p-2 md:group-data-[variant=inset]:p-2"
    )
  end

  def backdrop_classes
    "fixed inset-0 z-40 bg-black/50 invisible opacity-0 transition-[opacity,visibility] duration-200 " \
      "group-data-[mobile=open]:visible group-data-[mobile=open]:opacity-100 motion-reduce:transition-none md:hidden"
  end
end
