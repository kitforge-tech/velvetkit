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

  # @label Basic
  def basic; render_with_template; end

  # @label With Icons
  def with_icons; render_with_template; end

  # @label With Shortcuts
  def with_shortcuts; render_with_template; end

  # @label With Groups, Labels And Separators
  def with_groups_labels_and_separators; render_with_template; end

  # @label With Destructive Items
  def with_destructive_items; render_with_template; end

  # @label In Dialog
  def in_dialog; render_with_template; end

  # @label With Inset
  def with_inset; render_with_template; end
end
