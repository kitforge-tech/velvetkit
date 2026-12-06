# frozen_string_literal: true

class UI::CalendarPreview < ViewComponent::Preview
  # @label Playground
  # @param range toggle
  # @param months select { choices: [1, 2] }
  # @param limited toggle
  # @param monday_first toggle
  def playground(range: false, months: 1, limited: false, monday_first: true)
    render(UI::Calendar.new(range: range, months: months.to_i, name: "date", from_name: "from", to_name: "to",
                            min: (Date.current.beginning_of_month if limited),
                            max: (Date.current.end_of_month if limited),
                            week_starts_on: monday_first ? 1 : 0))
  end

  # @label Booking A Day
  def booking; render_with_template; end

  # @label Date Range, Two Months
  def range; render_with_template; end

  # @label Limits
  def limits; render_with_template; end
end
