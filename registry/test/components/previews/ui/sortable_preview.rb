# frozen_string_literal: true

class UI::SortablePreview < ViewComponent::Preview
  # @label List
  def list; render_with_template; end

  # @label Grid of Cards
  def cards; render_with_template; end

  # @label Whole Item, in a Row
  def row; render_with_template; end
end
