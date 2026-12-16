# frozen_string_literal: true

# The send button of a UI::PromptInput. While the agent works (`submitted` or
# `streaming`) the same button becomes Stop: it no longer submits the form, and
# a click sends a `ui--prompt-input:stop` event for your app to act on. The
# button is turned off while the box is empty.
class UI::PromptInput::Submit < UI::Base
  ACTIVE = %w[submitted streaming].freeze

  def initialize(status: "ready", send_label: nil, stop_label: nil, class: nil, **html_attrs)
    @status     = status.to_s
    @send_label = send_label
    @stop_label = stop_label
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def send_label = @send_label || t("ui.prompt_input.send", default: "Send")

  def stop_label = @stop_label || t("ui.prompt_input.stop", default: "Stop")

  def active?
    ACTIVE.include?(@status)
  end

  def call
    render(UI::Button.new(type: active? ? :button : :submit, size: :icon_sm, class: cn("rounded-full", @user_class),
                          aria: { label: active? ? stop_label : send_label },
                          data: { slot: "prompt-input-submit", "ui--prompt-input-target": "submit",
                                  action: "click->ui--prompt-input#stop",
                                  "send-label": send_label, "stop-label": stop_label,
                                  **(@html_attrs[:data] || {}) },
                          **@html_attrs.except(:data))) do
      safe_join([
        render(UI::Icon.new(name: "arrow-up", size: :xs, class: "group-data-[status=submitted]/prompt-input:hidden " \
                                                                 "group-data-[status=streaming]/prompt-input:hidden")),
        tag.span(class: "hidden size-3 rounded-[2px] bg-current group-data-[status=submitted]/prompt-input:block " \
                        "group-data-[status=streaming]/prompt-input:block", aria: { hidden: true })
      ])
    end
  end
end
