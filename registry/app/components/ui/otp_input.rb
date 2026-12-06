# frozen_string_literal: true

require "securerandom"

# A one-time code field, for the code an app sends by SMS or email. It shows one
# box for each character, but it is a single real <input> laid over them, so
# typing, paste, backspace, the browser's autofill and a phone's "from messages"
# suggestion all work as they do in any field, and the form posts one value.
#
#   <%= render(UI::OtpInput.new(name: "code", label: "Verification code")) %>
#   <%= render(UI::OtpInput.new(form: f, field: :code, length: 4, submit: true)) %>
#   <%= render(UI::OtpInput.new(name: "code", groups: [ 3, 3 ], type: :alphanumeric)) %>
#
# `type:` is `:numeric` (the default, with the number pad on phones) or
# `:alphanumeric`. Anything else that is typed or pasted is dropped, so pasting
# "123 456" fills six boxes. `groups:` splits the boxes with a dash and must add
# up to `length:`.
#
# When the last box is filled the controller fires `ui--otp-input:complete`
# with the code in `detail.value`. With `submit: true` it also submits the form.
class UI::OtpInput < UI::Base
  TYPES = {
    numeric:      { inputmode: "numeric", pattern: "[0-9]*" },
    alphanumeric: { inputmode: "text", pattern: "[A-Za-z0-9]*" }
  }.freeze

  SIZES = {
    sm:      "h-8 w-8 text-sm",
    default: "h-10 w-10 text-base",
    lg:      "h-12 w-12 text-xl"
  }.freeze

  SLOT = "relative flex items-center justify-center rounded-md border border-input bg-background " \
         "font-medium text-foreground transition-all select-none " \
         "data-[active]:z-10 data-[active]:ring-2 data-[active]:ring-primary " \
         "data-[active]:ring-offset-1 data-[active]:ring-offset-background"

  def initialize(length: 6, type: :numeric, groups: nil, size: :default, submit: false, autofocus: false,
                 form: nil, field: nil, label: nil, hint: nil, required: false, disabled: false, error: nil,
                 class: nil, **html_attrs)
    @length     = [ length.to_i, 1 ].max
    @type       = TYPES.key?(type.to_sym) ? type.to_sym : :numeric
    @groups     = valid_groups(groups)
    @size       = SIZES.key?(size.to_sym) ? size.to_sym : :default
    @submit     = submit
    @autofocus  = autofocus
    @form       = form
    @field      = field
    @required   = required
    @disabled   = disabled
    @input_id   = html_attrs[:id] || "ui-otp-input-#{SecureRandom.hex(4)}"
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
    @wrapper    = UI::FormField.new(label: label, hint: hint, error: error,
                                    required: required, disabled: disabled,
                                    form: form, field: field, for: @input_id)
  end

  attr_reader :wrapper, :length

  def form_field? = @form.present? && @field.present?

  def container_options
    { class: cn("relative inline-flex w-fit max-w-full", @user_class),
      data: { slot: "otp-input", controller: "ui--otp-input", "ui--otp-input-length-value": @length,
              "ui--otp-input-type-value": @type, "ui--otp-input-submit-value": @submit.to_s } }
  end

  # The boxes, in order, with the number of the first box of each group.
  def groups
    start = 0
    @groups.map { |size| (start...(start += size)).to_a }
  end

  def slot_classes
    cn(SLOT, SIZES[@size], ("border-destructive data-[active]:ring-destructive" if wrapper.error?),
       ("opacity-50" if @disabled))
  end

  def input_options
    opts = @html_attrs.dup
    opts[:id]                = @input_id
    opts[:class]             = "absolute inset-0 h-full w-full cursor-text bg-transparent text-transparent " \
                               "caret-transparent opacity-0 outline-none disabled:cursor-not-allowed"
    opts[:maxlength]         = @length
    opts[:autocomplete]      = "one-time-code"
    opts[:inputmode]         = TYPES[@type][:inputmode]
    opts[:pattern]           = TYPES[@type][:pattern]
    opts[:spellcheck]        = "false"
    opts[:autofocus]         = true if @autofocus
    opts[:disabled]          = true if @disabled
    opts[:required]          = true if @required
    opts[:"aria-invalid"]    = "true" if wrapper.error?
    opts[:"aria-describedby"] = wrapper.describedby if wrapper.describedby
    opts[:"aria-label"]      = t("ui.otp_input.label", default: "Verification code") unless wrapper.render_label?
    opts[:data]              = (opts[:data] || {}).merge("ui--otp-input-target": "input",
                                                         action: input_actions(opts.dig(:data, :action)))
    opts
  end

  # The builder names the field itself and sets type="text".
  def builder_options = input_options.except(:name)

  private

  def input_actions(extra)
    [ "input->ui--otp-input#sync paste->ui--otp-input#paste focus->ui--otp-input#sync blur->ui--otp-input#sync " \
      "pointerdown->ui--otp-input#pointerdown keydown->ui--otp-input#keydown", extra ].compact.join(" ")
  end

  def valid_groups(groups)
    list = Array(groups).map(&:to_i)
    list.all?(&:positive?) && list.sum == @length ? list : [ @length ]
  end
end
