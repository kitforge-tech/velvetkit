# frozen_string_literal: true

# UI::Sortable — put a list, a row or a grid of cards in order by dragging.
#
#   <%= render(UI::Sortable.new(name: "task_ids[]")) do |list| %>
#     <% @tasks.each do |task| %>
#       <% list.with_item(value: task.id, label: task.name) { task.name } %>
#     <% end %>
#   <% end %>
#
# Each item has a grip: drag it (mouse or touch), or focus it and use the arrow
# keys. Escape, during a drag, puts the item back. `handle: false` drags the
# whole item instead, which on a touch screen then can't be used to scroll.
# `layout:` is :list, :row or :grid; `class:` replaces or adds to it.
#
# The new order: with `name:` each item carries a hidden field, so a form
# posts the values in the order shown. Or hear `ui--sortable:move`, whose
# detail has the `value` moved, `from`, `to` and the whole `order`:
#
#   <div data-controller="board" data-action="ui--sortable:move->board#save">
#
# Your own markup can have the behaviour without this component: put
# data-controller="ui--sortable" on a container, data-ui--sortable-target="item"
# on the things in it (siblings), and data-ui--sortable-handle on each grip.
class UI::Sortable < UI::Base
  LAYOUTS = {
    list: "flex flex-col gap-2",
    row: "flex flex-wrap gap-2",
    grid: "grid grid-cols-2 gap-3 sm:grid-cols-3"
  }.freeze

  renders_many :items, ->(**args) { UI::Sortable::Item.new(name: @name, handle: @handle, **args) }

  def initialize(name: nil, layout: :list, handle: true, class: nil, **html_attrs)
    @name       = name
    @layout     = layout
    @handle     = handle
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def classes = cn(LAYOUTS.fetch(@layout), @user_class)

  def root_attrs
    data = (@html_attrs[:data] || {}).dup
    data[:controller] = [ "ui--sortable", data[:controller] ].compact.join(" ")
    data["ui--sortable-moved-value"] = t("ui.sortable.moved", default: "%{label}, %{position} of %{total}")
    @html_attrs.except(:data).merge(data: data)
  end
end
