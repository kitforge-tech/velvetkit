# frozen_string_literal: true

class UI::HoverCard::Content < UI::Base
  variants(
    base: "z-50 w-64 rounded-md border bg-popover p-4 text-sm text-popover-foreground shadow-md outline-none " \
          "animate-in fade-in-0 zoom-in-95 data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=closed]:zoom-out-95 " \
          "data-[side=bottom]:slide-in-from-top-2 data-[side=left]:slide-in-from-right-2 " \
          "data-[side=right]:slide-in-from-left-2 data-[side=top]:slide-in-from-bottom-2",
    variants: {
      side: { top: "", right: "", bottom: "", left: "" },
      align: { start: "", center: "", end: "" }
    },
    defaults: { side: :bottom, align: :center }
  )

  def initialize(side: :bottom, align: :center, class: nil, **html_attrs)
    @side = side
    @align = align
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def set_hover_card_context(hover_card)
    @hover_card = hover_card
    @id = @html_attrs[:id] || "ui-hover-card-content-#{hover_card.id}"
  end

  def classes
    cn(variant_classes(side: @side, align: @align), @user_class)
  end

  def html_options
    opts = @html_attrs.dup
    opts[:id] = @id
    opts[:class] = classes
    opts[:hidden] = true
    opts[:"data-slot"] = "hover-card-content"
    opts[:"data-ui--hover-card-target"] = "content"
    opts[:"data-side"] = @side
    opts[:"data-align"] = @align
    opts
  end

  attr_reader :side, :align
end
