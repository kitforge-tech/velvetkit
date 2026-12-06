# frozen_string_literal: true

# UI::Calendar — a month calendar shown in the page, for picking a date or a
# range of two. UI::DatePicker is a typed field with a calendar that opens
# under it; this is the calendar by itself, for a booking page, a schedule
# sidebar or a filter that sits open.
#
#   <%= render(UI::Calendar.new(name: "booking[date]", value: @date, min: Date.current)) %>
#   <%= render(UI::Calendar.new(range: true, from: params[:from], to: params[:to], months: 2)) %>
#   <%= render(UI::Calendar.new(form: f, field: :starts_on)) %>
#
# The date is posted as an ISO date (2026-09-30) in a hidden field, or two for
# a range (`from_name:` and `to_name:`, or `from_field:` and `to_field:` on a
# form). Choosing a date fires `change` on the field, so a form can send
# itself, and a `ui--calendar:select` event with the ISO dates in
# `detail.dates`, for a page that wants to show something for that day.
#
# `min:` and `max:` grey out the days outside them. `months: 2` shows two
# months side by side, for a range; a narrow screen shows one. The week starts
# on Monday; `week_starts_on: 0` makes it Sunday.
#
# The calendar is Vanilla Calendar Pro, loaded with its stylesheet when the
# page shows one, so a page without a calendar downloads neither.
class UI::Calendar < UI::Base
  def initialize(name: nil, value: nil, form: nil, field: nil,
                 range: false, from: nil, to: nil, from_name: "from", to_name: "to", from_field: nil, to_field: nil,
                 months: 1, min: nil, max: nil, week_starts_on: 1, label: nil, class: nil, **html_attrs)
    @name           = name
    @value          = value
    @form           = form
    @field          = field
    @range          = range
    @from           = from
    @to             = to
    @from_name      = from_name
    @to_name        = to_name
    @from_field     = from_field
    @to_field       = to_field
    @months         = months.to_i >= 2 ? 2 : 1
    @min            = min
    @max            = max
    @week_starts_on = week_starts_on.to_i == 0 ? 0 : 1
    @label          = label
    @user_class     = binding.local_variable_get(:class)
    @html_attrs     = html_attrs
  end

  def range? = @range

  def self.iso(value)
    value.respond_to?(:strftime) ? value.strftime("%Y-%m-%d") : value.presence
  end

  # What each hidden field submits: [target, name, ISO value].
  def fields
    if range?
      [ [ :from, hidden_name(@from_field, @from_name), self.class.iso(bound(@from_field) || @from) ],
        [ :to, hidden_name(@to_field, @to_name), self.class.iso(bound(@to_field) || @to) ] ]
    else
      [ [ :date, hidden_name(@field, @name), self.class.iso(bound(@field) || @value) ] ]
    end
  end

  def root_attrs
    attrs = @html_attrs.except(:data)
    attrs[:role] = "group"
    attrs[:"aria-label"] = @label.presence || t("ui.calendar.label", default: "Calendar")
    attrs[:class] = cn("velvetkit-calendar w-fit max-w-full rounded-md border bg-popover p-2 text-popover-foreground", @user_class)
    attrs[:data] = { slot: "calendar", controller: "ui--calendar",
                     # Propshaft digests the filenames, so the URLs come from Ruby.
                     "ui--calendar-module-url-value": helpers.asset_path("vanilla_calendar.js"),
                     "ui--calendar-style-url-value": helpers.asset_path("vanilla_calendar.css"),
                     "ui--calendar-range-value": range?,
                     "ui--calendar-months-value": @months,
                     "ui--calendar-min-value": self.class.iso(@min),
                     "ui--calendar-max-value": self.class.iso(@max),
                     "ui--calendar-week-starts-on-value": @week_starts_on,
                     "ui--calendar-locale-value": I18n.locale == :en ? "en-IN" : I18n.locale.to_s,
                     "ui--calendar-labels-value": labels.to_json }
                   .merge(@html_attrs[:data] || {}).compact
    attrs
  end

  def labels
    { pickEnd: t("ui.calendar.pick_end", default: "Now pick an end date"),
      previous: t("ui.calendar.previous", default: "Previous month"),
      next: t("ui.calendar.next", default: "Next month") }
  end

  private

  def hidden_name(field, name)
    return "#{@form.object_name}[#{field}]" if @form && field

    name
  end

  def bound(field)
    return nil unless @form && field && @form.object.respond_to?(field)

    @form.object.public_send(field)
  end
end
