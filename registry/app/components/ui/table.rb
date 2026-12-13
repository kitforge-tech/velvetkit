# frozen_string_literal: true

# UI::Table — a data table.
#
# Lists get long and phones are narrow, so the table is always wrapped in a
# horizontal scroll container rather than allowed to break the page layout.
#
# Usage:
#   <%= render(UI::Table.new(caption: "Invoices")) do |table| %>
#     <% table.with_head do |head| %>
#       <% head.with_column { "Customer" } %>
#       <% head.with_column(align: :end) { "Amount" } %>
#     <% end %>
#     <% @invoices.each do |invoice| %>
#       <% table.with_row do |row| %>
#         <% row.with_cell { invoice.customer.name } %>
#         <% row.with_cell(align: :end) { number_to_currency(invoice.amount) } %>
#       <% end %>
#     <% end %>
#     <% table.with_empty_state { "No invoices yet" } %>
#   <% end %>
#
# A column sorts on the server: give it the link that sorts by it, and which
# way it's sorted now, and the header becomes that link with an arrow, read
# out by screen readers as sorted (aria-sort).
#
#   <% head.with_column(sort_href: invoices_path(sort: "amount", dir: "desc"), sorted: :asc) { "Amount" } %>
#
# `selection: "ids[]"` adds a checkbox to each row, named that, with the
# value each row gives (`with_row(value: invoice.id, label: invoice.number)`),
# and a box in the header for all of them (made with UI::SelectionBar.checkbox). `form:` is the id of the form the
# boxes post with, when the table isn't inside it. A `UI::SelectionBar` for
# the table counts what's chosen, shows the actions for it and handles
# select-all and Shift-click.
#
# `with_footer_row` adds a row under the body, for totals. `header: true` on a
# cell makes it the row's header (<th scope="row">).
#
# Editing. Give the table `save_url:` and say which cells can be edited, with
# `edit:` (:text, :number, :select or :date), the parameter `name:` and the `value:`.
# `options:` lists a select's choices, `input:` passes attributes to the field
# (min, max, step, required). A cell without `edit:` is plain text, showing its
# block or else its value, so a locked cell is `edit: (:number unless paid)`.
#
#   <%= render(UI::Table.new(save_url: lines_path)) do |table| %>
#     ...
#     <% row.with_cell(edit: :number, name: "lines[#{line.id}][quantity]", value: line.quantity) %>
#
# `input: { searchable: true }` puts a search box in a select's list. In the
# fields, Up and Down move between rows, and cells copied from a spreadsheet
# paste across the fields from the one you're in.
#
# Changes wait for "Save changes", or save as each field is left with
# `autosave: true`. `autosave_toggle: true` lets the user choose. Either way the
# changed fields go to `save_url` as a PATCH, under the names you gave. Answer
# 2xx when they're saved (a Turbo Stream in the answer is applied), or 422 with
# {"errors": {"lines[12][quantity]": "must be positive"}} and save none of them.
# Locking a cell only hides the field: check in the controller what may change.
#
# `resizable: true` puts a handle on each header's right edge: drag it, or focus
# it and use the arrow keys, to change the column's width; double-click puts it
# back. Give the table an `id:` and the widths are kept while the page stays,
# through a sort or a page change in a Turbo Frame. A reload starts afresh.
# `fit_button: true` adds a "Fit columns" button above the table, which makes
# each column as wide as the longest thing in it.
#
# `size: :sm` tightens the rows and `striped: true` shades every other one.
# `loading: true` shows `loading_rows:` placeholder rows in place of the rows,
# for a list still on its way (a lazy Turbo Frame's first content, say).
# `sticky_column: true` holds the first column while the rest scroll sideways.
#
# `column_menu: true` adds a "Columns" button with a switch for each column;
# `with_column(hideable: false)` keeps one from being hidden. With
# `reorderable: true` the list can be dragged to order the columns, too. `expandable: true` lets a
# row carry more under it: `row.with_detail { ... }`. `stacked: true` shows each
# row as a list of labelled values on a narrow screen. Column widths, hidden
# columns and open rows aren't saved across a reload.
#
# `reorderable: true` gives each header a grip: drag it, by mouse or touch, and
# the other columns make way (Escape puts it back), or focus it and use the
# arrow keys. A column under a cell that
# spans several (a total's label) stays where it is.
#
# Rows in the user's order. `reorder_url:` gives each row with a `value:` a grip
# to drag it by (or focus it and use the arrow keys). Each move is sent to the
# URL as a PATCH: `id` (the row's value), `position` (where it now is) and
# `ids[]` (every row shown, in order). Give rows their `position:` and the
# position sent is the one of the place it took, so a list split into pages
# keeps its numbering; a cell with `data: { row_position: "" }` is renumbered to
# match. Answer 2xx when it's saved, or the rows go back.
#
#   <%= render(UI::Table.new(reorder_url: positions_tasks_path)) do |table| %>
#     ...
#     <% table.with_row(value: task.id, label: task.name, position: task.position) do |row| %>
#
#   def positions
#     tasks = Current.account.tasks.where(id: params[:ids])
#     slots = tasks.map(&:position).sort
#     Task.transaction do
#       params[:ids].zip(slots) { |id, position| tasks.find { _1.id.to_s == id }.update!(position: position) }
#     end
#     head :no_content
#   end
#
# (With acts_as_list, `task.insert_at(params[:position].to_i)` does it.) Leave
# `reorder_url:` off while the list is sorted or filtered some other way.
#
# `sticky_header: true` keeps the header in sight while the rows scroll under
# it, inside `max_height:` ("32rem"); the table scrolls in its own box then.
class UI::Table < UI::Base
  renders_one :head, ->(**args) { UI::Table::Head.new(selection: @selection, expandable: @expandable, movable: moving_rows?, sticky: @sticky_header, form: @form, resizable: @resizable, reorderable: @reorderable, sticky_column: @sticky_column, **args) }
  renders_many :rows, ->(**args) { build_row(**args) }
  renders_many :footer_rows, ->(**args) { build_row(**args) }
  # Shown only when there are no rows, so an empty table reads as empty
  # rather than as a header with nothing under it.
  renders_one :empty_state

  def initialize(caption: nil, selection: nil, form: nil, sticky_header: false, max_height: nil,
                 save_url: nil, autosave: false, autosave_toggle: false, resizable: false, fit_button: false,
                 size: :default, striped: false, loading: false, loading_rows: 5, sticky_column: false,
                 column_menu: false, expandable: false, stacked: false, reorderable: false, reorder_url: nil,
                 class: nil, **html_attrs)
    raise ArgumentError, "fit_button: needs resizable: true" if fit_button && !resizable

    @size       = size
    @striped    = striped
    @loading    = loading
    @loading_rows = loading_rows
    @sticky_column = sticky_column
    @column_menu = column_menu
    raise ArgumentError, "reorder_url: can't be used with expandable: true" if reorder_url && expandable

    @reorder_url = reorder_url
    @reorderable = reorderable
    @expandable = expandable
    @stacked    = stacked
    @fit_button = fit_button
    @resizable  = resizable
    @save_url   = save_url
    @autosave   = autosave
    @autosave_toggle = autosave_toggle
    @caption    = caption
    @selection  = selection
    @form       = form
    @sticky_header = sticky_header
    @max_height = max_height
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  attr_reader :caption, :autosave

  def editing? = @save_url.present?
  def autosave_toggle? = @autosave_toggle

  def edit_data
    { controller: "ui--table-edit",
      action: "input->ui--table-edit#track change->ui--table-edit#commit keydown->ui--table-edit#keydown paste->ui--table-edit#paste",
      "ui--table-edit-url-value": @save_url,
      "ui--table-edit-autosave-value": @autosave,
      "ui--table-edit-messages-value": edit_messages.to_json }
  end

  # Once a column has been dragged the widths are fixed, and what doesn't fit
  # is cut off rather than wrapped.
  RESIZED = "data-[resized]:table-fixed data-[resized]:[&_td]:overflow-hidden data-[resized]:[&_td]:text-ellipsis " \
            "data-[resized]:[&_td]:whitespace-nowrap data-[resized]:[&_th]:overflow-hidden data-[resized]:[&_th]:text-ellipsis " \
            "data-[resized]:[&_td_input]:min-w-0 data-[resized]:[&_td_[role=combobox]]:min-w-0"

  # Keeps a right-aligned header clear of its resize handle, and its cells in
  # line with it.
  # Not on the grip and checkbox cells, which the sticky column counts on being
  # 2rem, and less on cells with a field, which has padding of its own.
  HANDLE_ROOM = "[&_th]:pe-3 [&_td]:pe-3 [&_th[data-lead]]:pe-1 [&_td[data-lead]]:pe-1 [&_td[data-editor]]:pe-2"

  SIZES = { default: nil, sm: "[&_th]:h-8 [&_td]:py-1 text-xs" }.freeze
  # Rows that only show another row's detail aren't counted.
  STRIPES = "[&_tbody_tr:nth-child(even_of_:not([data-detail]))]:bg-muted/40"
  # The cells that stay put, keyed by how many narrow ones (expander,
  # checkbox) sit before the first column. Each of those is 2rem wide.
  STICKY_COLUMN = [
    "[&_tr>*:nth-child(1)]:sticky [&_tr>*:nth-child(1)]:left-0 [&_tr>*:nth-child(1)]:z-[5] [&_tr>*:nth-child(1)]:bg-card " \
    "[&_thead_tr>*:nth-child(1)]:z-20 [&_thead_tr>*:nth-child(1)]:bg-muted",
    "[&_tr>*:nth-child(-n+2)]:sticky [&_tr>*:nth-child(1)]:left-0 [&_tr>*:nth-child(2)]:left-8 [&_tr>*:nth-child(-n+2)]:z-[5] " \
    "[&_tr>*:nth-child(-n+2)]:bg-card [&_thead_tr>*:nth-child(-n+2)]:z-20 [&_thead_tr>*:nth-child(-n+2)]:bg-muted",
    "[&_tr>*:nth-child(-n+3)]:sticky [&_tr>*:nth-child(1)]:left-0 [&_tr>*:nth-child(2)]:left-8 [&_tr>*:nth-child(3)]:left-16 " \
    "[&_tr>*:nth-child(-n+3)]:z-[5] [&_tr>*:nth-child(-n+3)]:bg-card [&_thead_tr>*:nth-child(-n+3)]:z-20 [&_thead_tr>*:nth-child(-n+3)]:bg-muted"
  ].freeze

  def loading? = @loading
  attr_reader :loading_rows

  # How many narrow cells come before the first column.
  def leading_columns = [ moving_rows?, @selection, @expandable ].count(&:itself)

  def moving_rows? = @reorder_url.present?

  def body_data
    return {} unless moving_rows?

    { controller: "ui--sortable", "ui--sortable-axis-value": "y" }
  end

  def position_data
    { controller: "ui--table-position", action: "ui--sortable:move->ui--table-position#save",
      "ui--table-position-url-value": @reorder_url,
      "ui--table-position-messages-value": {
        moved: t("ui.sortable.moved", default: "%{label}, %{position} of %{total}"),
        saving: t("ui.table.saving", default: "Saving…"),
        saved: t("ui.table.saved", default: "Saved"),
        failed: t("ui.table.save_failed", default: "Could not save")
      }.to_json }
  end

  DRAGGED_ROW = "[&_tr[data-dragging]]:relative [&_tr[data-dragging]]:z-30 [&_tr[data-dragging]]:bg-muted " \
                "[&_tr[data-dragging]]:shadow-lg"

  def expandable? = @expandable
  def column_menu? = @column_menu
  def toolbar? = fit_button? || column_menu?

  # What the menu lists: [ the column's first place, header text, can it hide ].
  # A column that can't be hidden is listed only when it can be moved.
  def pinned?(index) = @sticky_column && index.zero?

  def menu_columns
    return [] unless head?

    head.columns.each_with_index.filter_map do |column, index|
      label = strip_tags(column.to_s).strip
      next if label.blank? || !(column.hideable? || @reorderable)

      [ index + leading_columns, label, column.hideable?, pinned?(index) ]
    end
  end

  def reorderable? = @reorderable

  # The column in hand, lifted over the ones making way for it.
  DRAGGED = "[&_[data-dragging]]:bg-muted [&_[data-dragging]]:z-30 [&_[data-dragging]:not(.sticky)]:relative " \
            "[&_thead_[data-dragging]]:shadow-md"

  # The controllers that act on the whole table go on what holds it and the
  # toolbar, or on the table's own box when there is no toolbar.
  def controllers
    [ ("ui--table-reorder" if @reorderable), ("ui--table-resize" if resizable?), ("ui--table-columns" if column_menu?),
      ("ui--table-expand" if expandable?), ("ui--table-stack" if @stacked) ].compact.join(" ").presence
  end

  # Below `sm` each row is a block, and each cell a line with its header's text
  # before it (the stack controller puts that in data-label).
  STACKED = "max-sm:block max-sm:[&_thead]:sr-only max-sm:[&_tbody]:block max-sm:[&_tfoot]:block " \
            "max-sm:[&_tr]:block max-sm:[&_tr]:py-2 max-sm:[&_tr[hidden]]:hidden " \
            "max-sm:[&_td]:flex max-sm:[&_td]:items-center max-sm:[&_td]:justify-between max-sm:[&_td]:gap-4 " \
            "max-sm:[&_tbody_th]:block max-sm:[&_tfoot_th]:block max-sm:[&_td]:py-1 max-sm:[&_td]:text-right " \
            "max-sm:[&_td[data-label]]:before:content-[attr(data-label)] max-sm:[&_td[data-label]]:before:text-left " \
            "max-sm:[&_td[data-label]]:before:font-medium max-sm:[&_td[data-label]]:before:text-muted-foreground " \
            "max-sm:[&_td:empty]:hidden max-sm:[&_td[hidden]]:hidden " \
            "max-sm:[&_td[data-lead]]:inline-flex"

  def resizable? = @resizable
  def fit_button? = @fit_button

  def classes
    cn("w-full caption-bottom text-sm", SIZES.fetch(@size),
       { "#{HANDLE_ROOM} #{RESIZED}" => @resizable, STRIPES => @striped,
         STICKY_COLUMN[leading_columns] => @sticky_column, STACKED => @stacked, DRAGGED => @reorderable, DRAGGED_ROW => moving_rows? },
       @user_class)
  end

  def empty? = rows.none?

  def show_empty_state? = empty? && empty_state?

  # Spans the full width so the message centres under the header.
  def column_count = (head? ? head.columns.size : 1) + leading_columns

  def wrapper_attrs
    { class: cn("relative w-full overflow-x-auto rounded-md border border-border bg-card text-card-foreground", { "overflow-y-auto" => @max_height }),
      style: ("max-height: #{@max_height}" if @max_height), data: wrapper_data }
  end

  private

  def wrapper_data
    { slot: "table", controller: (controllers unless toolbar?) }.compact
  end

  def build_row(**args)
    UI::Table::Row.new(selection: @selection, form: @form, editing: editing?,
                       expandable: @expandable, movable: moving_rows?, span: -> { column_count }, **args)
  end

  def edit_messages
    { one: t("ui.table.unsaved.one", default: "%{count} unsaved change"),
      other: t("ui.table.unsaved.other", default: "%{count} unsaved changes"),
      saving: t("ui.table.saving", default: "Saving…"),
      saved: t("ui.table.saved", default: "Saved"),
      failed: t("ui.table.save_failed", default: "Could not save"),
      leave: t("ui.table.leave", default: "You have unsaved changes. Leave anyway?"),
      row: t("ui.table.row", default: "Row %{number}"),
      badDate: t("ui.table.bad_date", default: "Enter a date") }
  end
end
