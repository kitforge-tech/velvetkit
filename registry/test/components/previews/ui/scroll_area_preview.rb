# frozen_string_literal: true

class UI::ScrollAreaPreview < ViewComponent::Preview
  # @label Playground
  # @param orientation select { choices: [vertical, horizontal, both] }
  # @param scrollbar select { choices: [auto, hover, hidden] }
  # @param focusable toggle
  def playground(orientation: :vertical, scrollbar: :auto, focusable: true)
    render(UI::ScrollArea.new(orientation: orientation.to_sym, scrollbar: scrollbar.to_sym, focusable: focusable,
                              label: "Release notes", class: "h-64 w-80 rounded-md border p-4")) do
      tag.div(class: "w-[40rem] space-y-3 text-sm") do
        safe_join(Array.new(20) { |i| tag.p("Release 0.#{20 - i}.0: components, fixes and a few small changes to read down the page.") })
      end
    end
  end

  # @label Vertical List
  def vertical_list; render_with_template; end

  # @label Horizontal Row
  def horizontal_row; render_with_template; end

  # @label Both Directions
  def both_directions; render_with_template; end

  # @label Scrollbar Modes
  def scrollbar_modes; render_with_template; end

  # @label Links Inside
  def links_inside; render_with_template; end
end
