# frozen_string_literal: true

require "securerandom"

# A score out of five stars (or `max:`), shown or chosen.
#
# Shown, it fills to the nearest half star and reads as one image: "Rated 4.5
# out of 5". `show_value: true` prints the number beside the stars and
# `count:` how many ratings it's the average of.
#
#   <%= render(UI::Rating.new(value: 4.5, count: 128, show_value: true)) %>
#
# Given a `name:` (or `form:` and `field:`), it's a field: a radio for each
# half-star, so it posts in 0.5-point steps, resets with the form and needs no
# JavaScript. Arrow keys move between the half-star values. With JavaScript,
# hovering either half previews the score it gives.
#
#   <%= render(UI::Rating.new(name: "review[rating]", legend: "Your rating", required: true)) %>
#
# With JavaScript, choosing a score clears the field's error, as it's been
# answered. `thanks: true` then shows "Thank you for your rating" (or the
# string given) in its place. Resetting the form brings the error back.
# `show_value: true` prints the score beside the stars, "4.5/5", and keeps
# it to the one chosen; it goes back to where it started with the form.
#
#   <%= render(UI::Rating.new(form: f, field: :rating, legend: true, thanks: true)) %>
#
# As with RadioGroup, a `legend:` (and a `hint:` or `error:`) renders it
# through UI::Fieldset, which names the group and shows the model's errors when
# it's bound to a form; `legend: true` uses the attribute's name. Without a
# legend, `label:` is the field's hidden name ("Rating" if not given).
#
# `icon:` draws another icon from the library.
class UI::Rating < UI::Base
  variants(
    base: "inline-flex shrink-0 items-center",
    variants: {
      size: {
        sm:      "gap-0.5 [&_svg]:size-4",
        default: "gap-0.5 [&_svg]:size-5",
        lg:      "gap-1 [&_svg]:size-6"
      }
    },
    defaults: { size: :default }
  )

  # A filled star's colour, and an empty one's. The empty grey is a solid
  # token, not a see-through one: the icon's fill and stroke overlap, and a
  # see-through colour doubles where they do, outlining every empty star.
  ON  = "text-amber-500"
  OFF = "text-border dark:text-muted"

  # A field's star: lit when its own radio or a later one is checked, so the
  # stars up to the chosen one fill without JavaScript. While the pointer is
  # over the stars, the controller marks each one lit or not, which wins. A
  # star draws no focus ring: each is half a star wide, so a ring round one
  # cuts across the icon, and the lit stars already show the chosen score.
  #
  # The star under the pointer grows, both halves marked `data-hovered` by the
  # controller, and choosing it brings it back to size; choosing one from the
  # keyboard pops it instead. Each half scales from the star's middle
  # (STAR_ORIGIN), so the two move as one star.
  STAR = "relative cursor-pointer transition-[color,scale] text-border dark:text-muted " \
         "[input:checked+&]:text-amber-500 [&:has(~input:checked)]:text-amber-500 " \
         "data-[lit=true]:!text-amber-500 data-[lit=false]:!text-border dark:data-[lit=false]:!text-muted " \
         "data-[hovered=true]:z-10 motion-safe:data-[hovered=true]:scale-125"
  STAR_HALF_SIZE = { sm: "h-4 w-2", default: "h-5 w-2.5", lg: "h-6 w-3" }.freeze
  STAR_GAP = { sm: "me-0.5", default: "me-0.5", lg: "me-1" }.freeze
  STAR_ORIGIN = { start: "origin-right rtl:origin-left", end: "origin-left rtl:origin-right" }.freeze

  # Shows up to 30 digits on each side of the point.
  MAX_DIGITS = 30

  def initialize(value: nil, max: 5, size: :default, icon: "star",
                 show_value: false, count: nil,
                 name: nil, form: nil, field: nil, required: false, disabled: false, thanks: false,
                 label: nil, legend: nil, hint: nil, error: nil,
                 class: nil, **html_attrs)
    @value      = value
    @max        = max.is_a?(Numeric) && !max.finite? ? 5 : Integer(max)
    @size       = size
    @icon       = icon
    @show_value = show_value
    @count      = showable(count)
    @name       = name
    @form       = form
    @field      = field
    @required   = required
    @disabled   = disabled
    @thanks     = thanks
    @label      = label
    @legend     = legend
    @hint       = hint
    @error      = error
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  attr_reader :max, :icon

  def form_field? = @form.present? && @field.present?

  # A field when it has a name to post under; otherwise it shows a score.
  def input? = input_name.present?

  def input_name = form_field? ? "#{@form.object_name}[#{@field}]" : @name

  def score
    value = @value
    value = @form.object.public_send(@field) if value.nil? && form_field? && @form.object.respond_to?(@field)
    score = Float(value, exception: false)
    score.clamp(0, @max) unless score.nil? || score.nan?
  end

  # --- Shown ------------------------------------------------------------------

  # :full, :half or :empty for each star, to the nearest half.
  def fills
    halves = ((score || 0) * 2).round
    (1..@max).map { |star| halves >= star * 2 ? :full : (halves == star * 2 - 1 ? :half : :empty) }
  end

  # "4.5", "4" or "4,5": the score as the page's locale writes it.
  def formatted_score = ActiveSupport::NumberHelper.number_to_rounded(score || 0, precision: 1, strip_insignificant_zeros: true)

  def image_label = t("ui.rating.label", value: formatted_score, max: @max, default: "Rated %{value} out of %{max}")

  def count? = !@count.nil?
  def formatted_count = ActiveSupport::NumberHelper.number_to_delimited(@count)
  def count_label = t("ui.rating.count", count: @count, default: { one: "%{count} rating", other: "%{count} ratings" })
  def show_value? = @show_value

  def display_attrs
    @html_attrs.merge(class: cn("inline-flex items-center gap-1.5 text-sm", @user_class))
  end

  # --- Chosen -----------------------------------------------------------------

  # Twice the selected score, so a half-star radio is an integer step.
  def chosen_steps = score && (score * 2).round

  def group_id = @group_id ||= @html_attrs[:id] || "ui-rating-#{SecureRandom.hex(4)}"
  def option_id(value) = "#{group_id}-#{value}"
  def option_value(step)
    whole, half = step.divmod(2)
    half.zero? ? whole : "#{whole}.5"
  end
  def option_label(value) = t("ui.rating.option", count: value, max: @max, default: "%{count} out of %{max}")
  def required? = @required
  def disabled? = @disabled

  def thanks? = @thanks.present?
  def thanks_text = @thanks.is_a?(String) ? @thanks : t("ui.rating.thanks", default: "Thank you for your rating")
  def thanks_id = "#{group_id}-thanks"

  # "4.5/5", beside a field's stars; each star carries its own, for the
  # controller to show once it's chosen.
  def score_label = score_text(score || 0)
  def score_text(value)
    t("ui.rating.score", value: ActiveSupport::NumberHelper.number_to_rounded(value, precision: 1, strip_insignificant_zeros: true),
                         max: @max, default: "%{value}/%{max}")
  end
  def score_id = "#{group_id}-score"

  # The legend shows only when given: a bound field that's never been named
  # doesn't grow one when it has an error.
  def fieldset
    @fieldset ||= UI::Fieldset.new(legend: @legend.presence || false, hint: @hint, error: @error,
                                   form: @form, field: @field, required: @required, disabled: @disabled,
                                   role: "radiogroup", aria: group_aria)
  end

  # Without a legend to name it, the field's name is `label:`.
  def group_aria = { label: (@label.presence || t("ui.rating.name", default: "Rating") unless legend_names_it?) }.compact.merge(@html_attrs[:aria] || {})

  # `legend: true` names it only when bound to a form, from the attribute.
  def legend_names_it? = @legend == true ? form_field? : @legend.present?

  # Inside a fieldset, the fieldset has the role and the aria attributes that
  # name and describe the group; the stars' row keeps the rest.
  def stars_attrs
    wrapped = fieldset.wrap?
    attrs = @html_attrs.except(:id, :aria, :data)
    attrs[:role] = "radiogroup" unless wrapped
    attrs[:aria] = group_aria unless wrapped
    attrs[:id] = group_id
    attrs[:class] = cn(variant_classes(size: @size), "w-fit gap-0", @user_class)
    attrs[:data] = { controller: "ui--rating",
                     action: "mouseleave->ui--rating#reset reset@document->ui--rating#formReset",
                     "ui--rating-error-value": (fieldset.error_id if fieldset.error_message.present?),
                     "ui--rating-thanks-value": (thanks_id if thanks?),
                     "ui--rating-score-value": (score_id if show_value?) }
                   .compact.merge(@html_attrs[:data] || {})
    attrs
  end

  def star_classes(step)
    cn(STAR, STAR_HALF_SIZE.fetch(@size), (STAR_GAP.fetch(@size) if step.even? && step < @max * 2),
       STAR_ORIGIN.fetch(step.odd? ? :start : :end),
       { "cursor-not-allowed opacity-50" => @disabled })
  end

  def star_icon_classes(step) = cn("absolute inset-y-0 flex", step.odd? ? "start-0" : "-start-full")

  private

  # Only a count that can be shown.
  def showable(count)
    return count unless count.is_a?(Numeric)
    return nil unless count.finite? && count.abs < 10**MAX_DIGITS

    count.is_a?(BigDecimal) ? count.round(MAX_DIGITS) : count
  end
end
