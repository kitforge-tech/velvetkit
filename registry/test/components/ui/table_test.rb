# frozen_string_literal: true

require "test_helper"

class UI::TableTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_table
    render_inline(UI::Table.new) do |table|
      table.with_head do |head|
        head.with_column { "Name" }
        head.with_column(align: :end) { "Amount" }
      end
      table.with_row do |row|
        row.with_cell { "Aditi Rao" }
        row.with_cell(align: :end) { "12" }
      end
      table.with_row do |row|
        row.with_cell { "Arjun Nair" }
        row.with_cell(align: :end) { "13" }
      end
    end
  end

  def test_renders_a_semantic_table
    render_table
    assert_selector "table thead tr th", count: 2
    assert_selector "table tbody tr", count: 2
    assert_selector "table tbody tr:first-child td", text: "Aditi Rao"
  end

  # Screen readers announce a header cell differently from a data cell, so the
  # distinction has to be real markup rather than styling.
  def test_header_cells_are_th_with_a_scope
    render_table
    assert_equal "col", page.find("thead th", text: "Name")[:scope]
  end

  # A long table scrolls sideways on a phone rather than breaking the page.
  def test_wraps_the_table_in_a_horizontal_scroll_container
    render_table
    assert_includes page.find("div", match: :first)[:class].split, "overflow-x-auto"
  end

  def test_alignment_applies_to_matching_head_and_body_cells
    render_table
    assert_includes page.find("thead th", text: "Amount")[:class].split, "text-right"
    assert_includes page.find("tbody td", text: "12")[:class].split, "text-right"
  end

  def test_caption_is_rendered_when_given
    render_inline(UI::Table.new(caption: "Invoices")) do |table|
      table.with_row { |row| row.with_cell { "x" } }
    end
    assert_selector "table caption", text: "Invoices"
  end

  def test_no_caption_element_without_one
    render_table
    assert_no_selector "caption"
  end

  # An empty table should say so rather than render a bare header.
  def test_empty_state_replaces_the_body_when_there_are_no_rows
    render_inline(UI::Table.new) do |table|
      table.with_head { |head| head.with_column { "Name" } }
      table.with_empty_state { "No invoices yet" }
    end
    assert_text "No invoices yet"
    assert_no_selector "tbody tr td", text: "Aditi"
  end

  def test_empty_state_is_ignored_once_rows_exist
    render_inline(UI::Table.new) do |table|
      table.with_head { |head| head.with_column { "Name" } }
      table.with_empty_state { "No invoices yet" }
      table.with_row { |row| row.with_cell { "Aditi Rao" } }
    end
    assert_no_text "No invoices yet"
    assert_selector "tbody td", text: "Aditi Rao"
  end

  def test_rows_can_be_marked_selected
    render_inline(UI::Table.new) do |table|
      table.with_row(selected: true) { |row| row.with_cell { "Aditi" } }
    end
    assert_equal "true", page.find("tbody tr")[:"aria-selected"]
  end

  def test_user_class_overrides_default_via_tailwind_merge
    render_inline(UI::Table.new(class: "text-base")) do |table|
      table.with_row { |row| row.with_cell { "x" } }
    end
    classes = page.find("table")[:class].split
    assert_includes classes, "text-base"
    refute_includes classes, "text-sm"
  end

  def test_html_attrs_pass_through
    render_inline(UI::Table.new(id: "invoices", data: { test_id: "t" })) do |table|
      table.with_row { |row| row.with_cell { "x" } }
    end
    assert_selector "table#invoices[data-test-id='t']"
  end

  def render_editable(**options)
    render_inline(UI::Table.new(save_url: "/lines", **options)) do |table|
      table.with_head { |head| %w[Item Quantity Status Note].each { |name| head.with_column { name } } }
      table.with_row(label: "Paper") do |row|
        row.with_cell(header: true) { "Paper" }
        row.with_cell(edit: :number, name: "lines[1][quantity]", value: 2, input: { min: 1 })
        row.with_cell(edit: :select, name: "lines[1][status]", value: "paid", options: [ %w[Open open], %w[Paid paid] ])
        row.with_cell(edit: nil, name: "lines[1][note]", value: "Locked")
      end
    end
  end

  def test_only_marked_cells_have_a_field
    render_editable
    assert_selector "tbody input[type='number'][name='lines[1][quantity]'][value='2'][min='1']"
    assert_selector "tbody select[name='lines[1][status]'] option[selected]", text: "Paid"
    assert_selector "tbody td", text: "Locked"
    assert_no_selector "[name='lines[1][note]']"
    assert_selector "[data-table-edit-field]", count: 2
  end

  def test_locked_select_shows_the_label_of_its_value
    render_inline(UI::Table.new) do |table|
      table.with_row { |row| row.with_cell(value: "paid", options: [ %w[Paid paid] ]) }
    end
    assert_selector "td", text: "Paid"
  end

  def test_an_editable_table_has_the_controller_and_hidden_buttons
    render_editable(autosave: true)
    assert_selector "[data-controller='ui--table-edit'][data-ui--table-edit-url-value='/lines']"
    assert_selector "[data-ui--table-edit-autosave-value='true']"
    assert_selector "button[hidden]", text: "Save changes", visible: false
    assert_selector "button[hidden]", text: "Discard", visible: false
    assert_no_selector "[role='switch']"
  end

  def test_the_autosave_switch_is_the_callers_choice
    render_editable(autosave_toggle: true)
    assert_selector "input[role='switch']", visible: :all
    assert_text "Autosave"
  end

  def test_a_table_without_save_url_has_no_controller
    render_table
    assert_no_selector "[data-controller]"
  end

  def test_edit_needs_save_url_name_and_a_known_editor
    assert_raises(ArgumentError) { UI::Table::Cell.new(edit: :text, name: "a") }
    assert_raises(ArgumentError) { UI::Table::Cell.new(edit: :text, editing: true) }
    assert_raises(ArgumentError) { UI::Table::Cell.new(edit: :colour, name: "a", editing: true) }
  end

  def test_a_header_cell_names_its_row
    render_editable
    assert_selector "tbody th[scope='row']", text: "Paper"
  end

  def test_footer_rows_go_under_the_body
    render_inline(UI::Table.new) do |table|
      table.with_row { |row| row.with_cell { "Paper" } }
      table.with_footer_row { |row| row.with_cell { "Total" } }
    end
    assert_selector "table tfoot tr td", text: "Total"
    assert_selector "table tbody tr", count: 1
  end

  def test_no_footer_element_without_a_footer_row
    render_table
    assert_no_selector "tfoot"
  end

  def test_a_select_cell_uses_the_kit_dropdown
    render_editable
    assert_selector "tbody td [data-controller='ui--select'] button[role='combobox']", text: "Paid"
  end

  # A patterned or tinted page must not show through the rows.
  def test_the_table_has_its_own_surface
    render_table
    assert_includes page.find("div[data-slot='table']")[:class].split, "bg-card"
  end

  def test_resizable_columns_have_a_focusable_handle
    render_inline(UI::Table.new(resizable: true)) do |table|
      table.with_head { |head| 2.times { head.with_column { "Name" } } }
    end
    assert_selector "[data-slot='table'][data-controller='ui--table-resize']"
    assert_selector "th [role='separator'][tabindex='0'][aria-label='Resize column']", count: 2
  end

  def test_columns_have_no_handle_unless_asked_for
    render_table
    assert_no_selector "[role='separator']"
  end

  # `relative` would take the place of `sticky` and the header would scroll away.
  def test_a_resizable_header_can_still_be_sticky
    render_inline(UI::Table.new(resizable: true, sticky_header: true)) do |table|
      table.with_head { |head| head.with_column { "Name" } }
    end
    classes = page.find("th")[:class].split
    assert_includes classes, "sticky"
    refute_includes classes, "relative"
  end

  def test_fit_button_shares_the_controller_with_the_table
    render_inline(UI::Table.new(resizable: true, fit_button: true)) do |table|
      table.with_head { |head| head.with_column { "Name" } }
    end
    assert_selector "[data-controller='ui--table-resize']", count: 1
    assert_selector "[data-controller='ui--table-resize'] button[data-action='ui--table-resize#fitColumns']", text: "Fit columns"
    assert_selector "[data-controller='ui--table-resize'] [data-slot='table'] table"
  end

  def test_fit_button_needs_resizable_columns
    assert_raises(ArgumentError) { UI::Table.new(fit_button: true) }
  end

  def test_compact_and_striped_add_their_classes
    render_inline(UI::Table.new(size: :sm, striped: true)) { |table| table.with_row { |row| row.with_cell { "x" } } }
    classes = page.find("table")[:class]
    assert_includes classes, "[&_td]:py-1"
    assert_includes classes, "nth-child(even_of_"
  end

  def test_loading_shows_placeholder_rows_and_says_so
    render_inline(UI::Table.new(loading: true, loading_rows: 3)) do |table|
      table.with_head { |head| 2.times { head.with_column { "Name" } } }
      table.with_row { |row| row.with_cell { "Not yet" } }
      table.with_empty_state { "Nothing" }
    end
    assert_selector "table[aria-busy='true'] tbody tr", count: 3
    assert_selector "tbody tr:first-child td", count: 2
    assert_text "Loading…"
    assert_no_text "Not yet"
    assert_no_text "Nothing"
  end

  def test_sticky_column_allows_for_the_checkbox
    render_inline(UI::Table.new(sticky_column: true, selection: "ids[]")) do |table|
      table.with_row(value: 1) { |row| row.with_cell { "x" } }
    end
    assert_includes page.find("table")[:class], "[&_tr>*:nth-child(2)]:left-8"
  end

  def render_orders(**options)
    render_inline(UI::Table.new(**options)) do |table|
      table.with_head do |head|
        head.with_column(hideable: false) { "Order" }
        head.with_column { "City" }
      end
      table.with_row(label: "A1") do |row|
        row.with_cell { "A1" }
        row.with_cell { "Kochi" }
        row.with_detail { "Two items" } if options[:expandable]
      end
    end
  end

  def test_column_menu_has_a_switch_for_what_can_be_hidden
    render_orders(column_menu: true)
    assert_selector "[data-controller='ui--table-columns'] input[role='switch'][data-ui--table-columns-index-param]", visible: :all, count: 1
    assert_selector "button", text: "Columns"
    assert_no_selector "[data-controller='ui--sortable']"
  end

  # All of them, to be put in order; the one that names the row stays on.
  def test_a_reorderable_column_menu_is_a_sortable_list
    render_orders(column_menu: true, reorderable: true)
    assert_selector "[data-table-column-list] li", visible: :all, count: 2
    assert_selector "li input[role='switch'][disabled]", visible: :all, count: 1
  end

  def test_an_expandable_row_has_a_button_and_a_hidden_row
    render_orders(expandable: true)
    button = page.find("tbody button[aria-expanded='false']")
    assert_equal "Details of A1", button[:"aria-label"]
    assert_selector "tr##{button[:'aria-controls']}[hidden] td[colspan='3']", text: "Two items", visible: :all
    assert_selector "thead th", count: 3
  end

  def test_stacked_puts_its_controller_on_the_table_box
    render_orders(stacked: true)
    assert_selector "[data-slot='table'][data-controller='ui--table-stack'] table"
  end

  def test_a_date_cell_uses_the_kit_date_picker
    render_inline(UI::Table.new(save_url: "/x")) do |table|
      table.with_row { |row| row.with_cell(edit: :date, name: "lines[1][date]", value: "2026-12-18") }
    end
    assert_selector "td [data-table-edit-date] [data-controller='ui--date-picker']"
    assert_selector "input[type='hidden'][name='lines[1][date]'][value='2026-12-18']", visible: :all
    assert_no_selector "input[type='date']"
  end

  def test_reorderable_headers_have_a_grip
    render_orders(reorderable: true)
    assert_selector "[data-slot='table'][data-controller='ui--table-reorder']"
    assert_selector "thead th button[aria-label='Move column'][data-action*='pointerdown->ui--table-reorder#start']", count: 2
  end

  def test_reorder_connects_before_resize_and_the_column_menu
    render_orders(reorderable: true, resizable: true, column_menu: true)
    assert_selector "[data-controller='ui--table-reorder ui--table-resize ui--table-columns']"
  end

  def test_reorder_url_gives_each_row_a_grip_and_a_sortable_body
    render_inline(UI::Table.new(reorder_url: "/positions")) do |table|
      table.with_head { |head| head.with_column { "Task" } }
      table.with_row(value: 7, label: "Design", position: 3) { |row| row.with_cell { "Design" } }
      table.with_footer_row { |row| row.with_cell { "Total" } }
    end
    assert_selector "[data-controller='ui--table-position'][data-ui--table-position-url-value='/positions']"
    assert_selector "tbody[data-controller='ui--sortable'][data-ui--sortable-axis-value='y']"
    assert_selector "tbody tr[data-ui--sortable-target='item'][data-value='7'][data-position='3']"
    assert_selector "tbody button[data-ui--sortable-handle][aria-label='Move Design']"
    assert_selector "thead th", count: 2
    assert_selector "tfoot td", count: 2
    assert_no_selector "tfoot button"
  end

  def test_rows_cannot_be_both_reordered_and_expanded
    assert_raises(ArgumentError) { UI::Table.new(reorder_url: "/p", expandable: true) }
  end

  def test_the_sticky_column_has_no_grip_and_stays_out_of_the_sortable_list
    render_inline(UI::Table.new(reorderable: true, column_menu: true, sticky_column: true)) do |table|
      table.with_head do |head|
        head.with_column { "Order" }
        head.with_column { "City" }
      end
    end
    assert_selector "thead th button[aria-label='Move column']", count: 1
    assert_selector "[data-table-column-list] li", count: 1, visible: :all
  end
end
