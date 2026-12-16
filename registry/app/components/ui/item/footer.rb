# frozen_string_literal: true

# A band across the bottom of a row, below its media and content.
class UI::Item::Footer < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("flex basis-full items-center justify-between gap-2", @user_class),
      data: { slot: "item-footer", **(@html_attrs[:data] || {}) } }
  end
end
