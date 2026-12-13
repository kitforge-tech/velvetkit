# frozen_string_literal: true

require "securerandom"

# A data cell. With `edit:` it holds a field for the value; see UI::Table.
class UI::Table::Cell < UI::Base
  EDITORS = %i[text number select date].freeze

  # The field looks like the cell's text until it's pointed at or focused.
  # The left padding puts its text in line with the cells that have no field.
  FIELD = "h-8 border-transparent bg-transparent pl-[3px] text-[length:inherit] hover:border-input focus:bg-background"

  # Without the browser's arrows: they're hidden until hover, but keep their
  # room, which pushes the number out of line with the cells around it. The
  # arrow keys move between cells.
  NUMBER = "min-w-20 pr-[3px] tabular-nums [appearance:textfield] [&::-webkit-inner-spin-button]:appearance-none " \
           "[&::-webkit-outer-spin-button]:appearance-none"

  def initialize(align: :start, header: false, edit: nil, name: nil, value: nil, options: [],
                 label: nil, input: {}, editing: false, class: nil, **html_attrs)
    @align      = align
    @header     = header
    @edit       = edit&.to_sym
    @name       = name
    @value      = value
    @options    = options
    @label      = label
    @input      = input
    @editing    = editing
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
    validate! if @edit
  end

  attr_reader :options, :value

  def edit? = !@edit.nil?
  def select? = @edit == :select
  def date? = @edit == :date
  def tag_name = @header ? :th : :td

  def error_id
    @error_id ||= "ui-table-error-#{SecureRandom.hex(4)}"
  end

  def cell_attrs
    attrs = { class: classes, **@html_attrs }
    attrs[:scope] = "row" if @header
    attrs[:data] = { editor: @edit }.merge(attrs[:data] || {}) if edit?
    attrs
  end

  def classes
    cn("p-2 align-middle",
       UI::Table::Column::ALIGNMENTS.fetch(@align, UI::Table::Column::ALIGNMENTS[:start]),
       { "font-medium" => @header,
         "p-1 transition-colors data-[state=dirty]:bg-primary/10 data-[state=saving]:opacity-60 " \
         "data-[state=saved]:bg-primary/5 data-[state=error]:bg-destructive/10" => edit? },
       @user_class)
  end

  def field_attrs
    data = { table_edit_field: "" }.merge(@input[:data] || {})
    attrs = { autocomplete: "off", **@input.except(:data, :class), data: data }
    attrs[:"aria-label"] = @label if @label
    attrs
  end

  def field_classes(extra)
    cn(FIELD, extra, UI::Table::Column::ALIGNMENTS[@align], @input[:class])
  end

  def editor
    if date?
      UI::DatePicker.new(name: @name, value: value, label: false, hint: false, presets: false,
                         min: @input[:min], max: @input[:max], required: @input[:required],
                         class: cn("min-w-36 [&>div:first-child]:h-8 [&>div:first-child]:border-transparent " \
                                   "[&>div:first-child]:bg-transparent [&>div:first-child:hover]:border-input [&_input]:pl-[3px]", @input[:class]))
    elsif select?
      UI::Select.new(name: @name, options: options, selected: value, size: :sm,
                     class: field_classes("min-w-28 shadow-none"), **field_attrs)
    else
      UI::Input.new(type: @edit, name: @name, value: value, size: :sm,
                    class: field_classes({ NUMBER => @edit == :number, "min-w-32 pr-[3px]" => @edit == :text }),
                    **field_attrs)
    end
  end

  # What a cell that isn't edited shows when it has no block: the value, or for
  # a select the label that goes with it.
  def text
    pair = options.find { |option| option.is_a?(Array) && option.last.to_s == value.to_s }
    pair ? pair.first : value
  end

  private

  def validate!
    raise ArgumentError, "edit: is one of #{EDITORS.join(', ')}, not #{@edit}" unless EDITORS.include?(@edit)
    raise ArgumentError, "edit: needs name:, the parameter the value is saved as" if @name.blank?
    raise ArgumentError, "edit: needs UI::Table.new(save_url:)" unless @editing
  end
end
