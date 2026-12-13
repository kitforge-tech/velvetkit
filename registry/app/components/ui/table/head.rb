# frozen_string_literal: true

# The header row of a UI::Table.
class UI::Table::Head < UI::Base
  renders_many :columns, ->(**args) { UI::Table::Column.new(sticky: @sticky, resizable: @resizable, reorderable: @reorderable, **args) }

  def initialize(selection: nil, expandable: false, movable: false, sticky: false, form: nil, resizable: false, reorderable: false, sticky_column: false, class: nil, **html_attrs)
    @selection  = selection
    @expandable = expandable
    @movable    = movable
    @sticky     = sticky
    @form       = form
    @resizable  = resizable
    @reorderable = reorderable
    @sticky_column = sticky_column
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def before_render
    columns.first&.pin! if @sticky_column
  end

  def selection? = @selection.present?
  def expandable? = @expandable
  def movable? = @movable

  def select_all_box
    UI::SelectionBar.checkbox(:all, label: t("ui.table.select_all", default: "Select all rows"), form: nil)
  end

  def selection_cell_classes
    cn("h-10 w-px ps-3 pe-1 text-left align-middle [&>span]:flex [&>span]:w-fit", { "sticky top-0 z-10 bg-muted" => @sticky })
  end

  def classes = cn("border-b border-border bg-muted/50", @user_class)
end
