# frozen_string_literal: true

require "test_helper"

class UI::CalendarTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_calendar(**opts) = render_inline(UI::Calendar.new(**opts))

  def root = page.find("[data-slot='calendar']")
  def hidden = page.all("input[type='hidden']", visible: :all)

  def test_renders_a_group_with_the_controller_and_a_target_for_the_calendar
    render_calendar
    assert_selector "[data-slot='calendar'][data-controller='ui--calendar'][role='group']"
    assert_selector "[data-ui--calendar-target='calendar']"
  end

  def test_group_is_named
    render_calendar
    assert_selector "[role='group'][aria-label='Calendar']"
    render_calendar(label: "Pick a day")
    assert_selector "[role='group'][aria-label='Pick a day']"
  end

  def test_single_date_posts_one_iso_field
    render_calendar(name: "booking[date]", value: Date.new(2026, 8, 15))
    assert_equal 1, hidden.size
    assert_equal "booking[date]", hidden.first[:name]
    assert_equal "2026-08-15", hidden.first.value
  end

  def test_a_string_value_passes_through
    render_calendar(name: "d", value: "2026-08-15")
    assert_equal "2026-08-15", hidden.first.value
  end

  def test_no_value_posts_an_empty_field
    render_calendar(name: "d")
    assert_equal "", hidden.first.value.to_s
  end

  def test_range_posts_two_fields
    render_calendar(range: true, from: Date.new(2026, 9, 1), to: "2026-09-30")
    assert_equal %w[from to], hidden.map { |h| h[:name] }
    assert_equal %w[2026-09-01 2026-09-30], hidden.map(&:value)
    assert_selector "[data-ui--calendar-range-value='true']"
  end

  def test_range_names_can_be_changed
    render_calendar(range: true, from_name: "starts", to_name: "ends")
    assert_equal %w[starts ends], hidden.map { |h| h[:name] }
  end

  def test_range_has_a_status_line_and_a_single_date_does_not
    render_calendar(range: true)
    assert_selector "[role='status'][data-ui--calendar-target='status']"
    render_calendar
    assert_no_selector "[role='status']"
  end

  def test_limits_are_iso_dates
    render_calendar(min: Date.new(2026, 1, 1), max: "2026-12-31")
    assert_selector "[data-ui--calendar-min-value='2026-01-01'][data-ui--calendar-max-value='2026-12-31']"
  end

  def test_leaves_out_limits_that_are_not_set
    render_calendar
    assert_no_selector "[data-ui--calendar-min-value]"
    assert_no_selector "[data-ui--calendar-max-value]"
  end

  def test_months_is_one_or_two
    render_calendar(months: 2)
    assert_selector "[data-ui--calendar-months-value='2']"
    render_calendar(months: 5)
    assert_selector "[data-ui--calendar-months-value='2']"
    render_calendar(months: 0)
    assert_selector "[data-ui--calendar-months-value='1']"
  end

  def test_week_starts_on_monday_unless_told_otherwise
    render_calendar
    assert_selector "[data-ui--calendar-week-starts-on-value='1']"
    render_calendar(week_starts_on: 0)
    assert_selector "[data-ui--calendar-week-starts-on-value='0']"
  end

  def test_labels_come_from_the_locale
    render_calendar
    labels = JSON.parse(root["data-ui--calendar-labels-value"])
    assert_equal "Previous month", labels["previous"]
    assert_equal "Next month", labels["next"]
    assert_equal "Now pick an end date", labels["pickEnd"]
  end

  def test_asset_urls_are_passed_to_the_controller
    render_calendar
    assert_selector "[data-ui--calendar-module-url-value*='vanilla_calendar']"
    assert_selector "[data-ui--calendar-style-url-value*='vanilla_calendar']"
  end

  def test_kit_colours_sit_on_the_wrapper
    render_calendar
    assert_selector "[data-slot='calendar'].velvetkit-calendar.bg-popover"
  end

  def test_class_and_attribute_passthrough
    render_calendar(class: "mx-auto", id: "booking-calendar", data: { test: "x" })
    assert_selector "#booking-calendar.mx-auto[data-test='x'][data-controller='ui--calendar']"
  end

  Record = Struct.new(:starts_on, :ends_on)

  def test_binds_to_a_form_builder
    builder = ActionView::Helpers::FormBuilder.new(:event, Record.new(Date.new(2026, 5, 1), Date.new(2026, 5, 9)),
                                                   ActionView::Base.empty, {})
    render_calendar(form: builder, field: :starts_on)
    assert_equal "event[starts_on]", hidden.first[:name]
    assert_equal "2026-05-01", hidden.first.value

    render_calendar(form: builder, range: true, from_field: :starts_on, to_field: :ends_on)
    assert_equal %w[event[starts_on] event[ends_on]], hidden.map { |h| h[:name] }
    assert_equal %w[2026-05-01 2026-05-09], hidden.map(&:value)
  end
end
