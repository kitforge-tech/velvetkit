# frozen_string_literal: true

require "securerandom"

# A body row. In a table with `selection:`, `value:` is what its checkbox
# posts and `label:` names the row for it ("Select Acme").
class UI::Table::Row < UI::Base
  renders_many :cells, ->(**args) { UI::Table::Cell.new(editing: @editing, **args) }

  # More about the row, shown under it on demand (in a table with
  # `expandable: true`).
  renders_one :detail

  def initialize(expandable: false, span: nil, selected: false, value: nil, label: nil, selection: nil, form: nil, editing: false, class: nil, **html_attrs)
    @expandable = expandable
    @span       = span
    @selected   = selected
    @value      = value
    @label      = label
    @selection  = selection
    @form       = form
    @editing    = editing
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def selectable? = @selection.present? && !@value.nil?
  def selection_column? = @selection.present?
  def expandable? = @expandable
  def span = @span&.call

  def detail_id
    @detail_id ||= "ui-table-detail-#{SecureRandom.hex(4)}"
  end

  def toggle_label = t("ui.table.show_details", label: @label || @value, default: "Details of %{label}").strip

  def select_box
    UI::SelectionBar.checkbox(:item, name: @selection, value: @value, form: @form, checked: @selected,
                                   label: t("ui.table.select_row", label: @label || @value, default: "Select %{label}"))
  end

  def classes
    cn("border-b border-border transition-colors hover:bg-muted/50",
       "has-[[data-selection=item]:checked]:bg-primary/5 has-[[data-selection=item]:checked]:hover:bg-primary/10",
       { "bg-muted" => @selected && !selection_column? }, @user_class)
  end

  def html_options
    opts = @html_attrs.dup
    opts[:class] = classes
    # Names the row's fields, when no cell is its header.
    opts[:data] = { row_label: @label }.merge(opts[:data] || {}) if @editing && @label
    # aria-selected rather than colour alone, so the state is not conveyed by
    # appearance only. A row with a checkbox has that to say it instead.
    opts[:"aria-selected"] = "true" if @selected && !selection_column?
    opts
  end
end
