# frozen_string_literal: true

# UI::ContextMenu — a menu that opens where the pointer is, on right-click, or
# on a long press on a touch screen, or from the keyboard with the context-menu
# key or Shift+F10. It is for actions on the thing that was clicked: a row, a
# file, a photo. The items are the dropdown menu's (UI::Menu), so the two look
# and read the same.
#
#   <%= render(UI::ContextMenu.new) do |menu| %>
#     <% menu.with_trigger(class: "rounded-md border p-6") { "Right-click anywhere here" } %>
#     <% menu.with_content do |content| %>
#       <% content.with_item("Open") %>
#       <% content.with_item("Rename") %>
#       <% content.with_divider %>
#       <% content.with_item("Delete", variant: :destructive) %>
#     <% end %>
#   <% end %>
#
# Arrow keys, Home and End move between items, Enter or Space picks one, and
# Escape or Tab closes the menu, putting focus back where it was. Picking an
# item, scrolling or resizing closes it too.
#
# One menu can serve many things, for a table whose rows can't each hold a
# wrapper: put the menu around the whole table, and listen for what was clicked.
# `ui--context-menu:open` fires before the menu opens, with the clicked element
# in `detail.target`; calling `preventDefault()` on it leaves the browser's own
# menu (a right-click on the header, say), and otherwise it's the moment to
# switch items on or off for that row. `ui--context-menu:select` fires when an
# item is picked, with `detail.item` and the same `detail.target`.
#
# Right-click is easy to miss, and a touch screen needs a long press, so never
# make it the only way to reach an action: put the same actions in a UI::Menu
# or on the page. The trigger isn't a tab stop; `focusable: true` makes it one,
# for an area with nothing focusable inside it. `disabled: true` leaves the
# browser's own menu alone.
class UI::ContextMenu < UI::Base
  renders_one :trigger, ->(**opts) {
    UI::ContextMenu::Trigger.new(**opts).tap { |t| t.set_context_menu_context(self) }
  }
  renders_one :context_menu_content, ->(**opts) {
    UI::ContextMenu::Content.new(**opts).tap { |c| c.set_context_menu_context(self) }
  }
  # `with_content` reads better than `with_context_menu_content`.
  alias_method :with_content, :with_context_menu_content

  def initialize(disabled: false, focusable: false, class: nil, **html_attrs)
    @disabled   = disabled
    @focusable  = focusable
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
    @id = @html_attrs[:id] || "ui-context-menu-#{SecureRandom.hex(4)}"
  end

  attr_reader :id

  def disabled? = @disabled
  def focusable? = @focusable

  def root_classes = cn(@user_class)

  def root_data
    { slot: "context-menu", controller: "ui--context-menu",
      "ui--context-menu-disabled-value": disabled? }
      .merge(@html_attrs[:data] || {})
  end
end
