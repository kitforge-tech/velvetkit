# frozen_string_literal: true

# The editing examples save to /demo/table, which the docs site answers: a
# quantity over 100 is refused there.
class UI::TablePreview < ViewComponent::Preview
  # @label All Features Together
  def all_features; render_with_template; end

  # @label Customers
  def customers; render_with_template; end

  # @label Empty
  def empty; render_with_template; end

  # @label With Caption And Selection
  def with_caption; render_with_template; end

  # @label Sortable Columns
  def sortable; render_with_template; end

  # @label Rows to Select
  def selectable; render_with_template; end

  # @label Sticky Header
  def sticky_header; render_with_template; end

  # @label Editable Cells, Save Many Rows
  def editable; render_with_template; end

  # @label Editable Cells, Autosave
  def autosave; render_with_template; end

  # @label Compact and Striped
  def compact; render_with_template; end

  # @label Loading
  def loading; render_with_template; end

  # @label Sticky First Column
  def sticky_column; render_with_template; end

  # @label Reorder Rows
  def reorder_rows; render_with_template; end

  # @label Reorder Columns
  def reorder; render_with_template; end

  # @label Show and Hide Columns
  def column_menu; render_with_template; end

  # @label Expandable Rows
  def expandable; render_with_template; end

  # @label Stacked on a Phone
  def stacked; render_with_template; end

  # @label Resizable Columns
  def resizable; render_with_template; end

  # @label Date and Search Editors, Keys and Paste
  def editors; render_with_template; end

  # @label Search and Filters
  def filters; render_with_template; end

  # @label Footer, Row Actions and Pages
  def invoices; render_with_template; end
end
