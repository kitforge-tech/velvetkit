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

  # @label With Shortcuts
  def with_shortcuts; render_with_template; end

  # @label In Groups
  def in_groups; render_with_template; end

  # @label With Icons
  def with_icons; render_with_template; end

  # @label Destructive And Disabled
  def destructive_and_disabled; render_with_template; end

  # @label Inbox
  def inbox; render_with_template; end

  # @label Orders Table
  def orders_table; render_with_template; end

  # @label Kanban Board
  def kanban_board; render_with_template; end

  # @label Ways To Open It
  def ways_to_open; render_with_template; end
end
