# frozen_string_literal: true

# A header cell. Renders <th scope="col"> so assistive technology announces it
# as a header rather than as data.
#
# With `sort_href:` the header is a link that sorts by the column, and
# `sorted:` (:asc or :desc) says it's sorted that way now.
class UI::Table::Column < UI::Base
  ALIGNMENTS = { start: "text-left", center: "text-center", end: "text-right" }.freeze
  SORT_ICONS = { asc: "arrow-up", desc: "arrow-down", none: "chevrons-up-down" }.freeze

  def initialize(align: :start, sort_href: nil, sorted: nil, sticky: false, resizable: false, reorderable: false, hideable: true, class: nil, **html_attrs)
    @align      = align
    @sort_href  = sort_href
    @sorted     = sorted&.to_sym
    @sticky     = sticky
    @resizable  = resizable
    @hideable   = hideable
    @reorderable = reorderable
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def sortable? = @sort_href.present?
  def resizable? = @resizable
  def hideable? = @hideable
  # A column that stays put (the sticky one) has no grip, so nothing moves it
  # and nothing moves past it.
  def pin! = @reorderable = false

  def reorderable? = @reorderable

  def grip_attrs
    { type: "button",
      class: cn("me-1 inline-flex size-5 shrink-0 cursor-grab touch-none select-none items-center justify-center rounded-sm align-middle " \
                "text-muted-foreground/60 hover:text-foreground active:cursor-grabbing", UI::Base::FOCUS_RING),
      aria: { label: t("ui.table.move", default: "Move column") },
      data: { "ui--table-reorder-target": "grip",
              action: "pointerdown->ui--table-reorder#start keydown->ui--table-reorder#key" } }
  end

  # A line at the column's right edge, inside it so it isn't cut off.
  def handle_attrs
    { class: cn("absolute inset-y-1 right-[3px] w-2 cursor-col-resize touch-none select-none rounded-sm " \
                "after:absolute after:inset-y-1 after:left-1/2 after:w-px after:bg-border hover:after:bg-primary",
                UI::Base::FOCUS_RING),
      role: "separator", tabindex: 0, aria: { orientation: "vertical", label: t("ui.table.resize", default: "Resize column") },
      data: { "ui--table-resize-target": "handle",
              action: "pointerdown->ui--table-resize#start dblclick->ui--table-resize#reset keydown->ui--table-resize#key" } }
  end

  def sort_icon = SORT_ICONS.fetch(@sorted || :none, SORT_ICONS[:none])

  def th_attrs
    attrs = { scope: "col", class: classes, **@html_attrs }
    attrs[:"aria-sort"] = { asc: "ascending", desc: "descending" }[@sorted] if sortable? && @sorted
    attrs
  end

  def link_classes
    cn("-mx-2 inline-flex h-8 items-center gap-1.5 rounded-md px-2 hover:bg-accent hover:text-accent-foreground",
       { "flex-row-reverse" => @align == :end }, UI::Base::FOCUS_RING)
  end

  def icon_classes = cn("size-3.5", { "text-muted-foreground/60" => @sorted.nil? })

  def classes
    cn("h-10 px-2 align-middle font-medium text-foreground whitespace-nowrap",
       ALIGNMENTS.fetch(@align, ALIGNMENTS[:start]), { "sticky top-0 z-10 bg-muted" => @sticky, "relative" => @resizable && !@sticky }, @user_class)
  end
end
