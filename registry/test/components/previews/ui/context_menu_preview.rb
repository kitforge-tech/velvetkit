# frozen_string_literal: true

class UI::ContextMenuPreview < ViewComponent::Preview
  # @label Playground
  # @param disabled toggle
  # @param focusable toggle
  def playground(disabled: false, focusable: false)
    render(UI::ContextMenu.new(disabled: disabled, focusable: focusable)) do |menu|
      menu.with_trigger(class: "flex h-40 w-80 items-center justify-center rounded-md border border-dashed text-sm text-muted-foreground") do
        "Right-click here, or long-press on a touch screen"
      end
      menu.with_content(class: "w-48") do |content|
        content.with_label("Actions")
        content.with_item("Back")
        content.with_item("Forward", disabled: true)
        content.with_item("Reload")
        content.with_divider
        content.with_item("Delete", variant: :destructive)
      end
    end
  end

  # @label Empty Area
  def empty_area; render_with_template; end

  # @label Items And Empty Space
  def items_and_empty_space; render_with_template; end

  # @label Ways To Open It
  def ways_to_open; render_with_template; end

  # @label Button And Right-Click
  def button_and_right_click; render_with_template; end

  # @label File Rows
  def file_rows; render_with_template; end

  # @label In A Scrolling Box
  def in_a_scrolling_box; render_with_template; end
end
