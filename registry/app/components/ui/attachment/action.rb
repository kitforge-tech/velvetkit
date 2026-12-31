# frozen_string_literal: true

# One button in UI::Attachment::Actions. It shows only an icon, so `label:` is
# required and must name the action and the file: "Remove volunteer-report.pdf".
# The icon is `x` (remove). Pass `icon:` for another, such as "rotate-cw" for a
# retry, or a block to draw your own. Wire it up like any button: put it in a
# `button_to` form, give it a `data-action`, or make it a link.
class UI::Attachment::Action < UI::Base
  def initialize(label:, icon: "x", class: nil, **html_attrs)
    @label      = label
    @icon       = icon
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    render(UI::Button.new(variant: :ghost, size: :icon_sm, class: cn("size-6", @user_class), aria: { label: @label },
                          data: { slot: "attachment-action", **(@html_attrs[:data] || {}) },
                          **@html_attrs.except(:data))) do
      content.presence || render(UI::Icon.new(name: @icon, size: :xs))
    end
  end
end
