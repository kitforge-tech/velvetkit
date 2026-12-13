# frozen_string_literal: true

# One thing in a UI::Sortable. `value:` is what its place in the order is told
# by; `label:` names it to screen readers ("Move Design").
class UI::Sortable::Item < UI::Base
  def initialize(value:, label: nil, name: nil, handle: true, class: nil, **html_attrs)
    @value      = value
    @label      = label
    @name       = name
    @handle     = handle
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  attr_reader :value, :name

  def handle? = @handle

  def move_label = [ t("ui.sortable.move", default: "Move"), @label ].compact.join(" ")

  def classes
    cn("flex items-center gap-2 rounded-md border border-border bg-card p-2 text-sm text-card-foreground " \
       "transition-shadow data-[dragging]:relative data-[dragging]:z-10 data-[dragging]:shadow-lg",
       { "cursor-grab touch-none select-none data-[dragging]:cursor-grabbing #{UI::Base::FOCUS_RING}" => !@handle },
       @user_class)
  end

  def item_attrs
    data = (@html_attrs[:data] || {}).merge("ui--sortable-target": "item", value: @value)
    data[:label] = @label if @label
    attrs = @html_attrs.except(:data).merge(class: classes, data: data)
    attrs.merge!(tabindex: 0, aria: { label: move_label }) unless @handle
    attrs
  end

  def handle_classes
    cn("flex size-6 shrink-0 cursor-grab touch-none select-none items-center justify-center rounded-sm " \
       "text-muted-foreground hover:text-foreground active:cursor-grabbing", UI::Base::FOCUS_RING)
  end
end
