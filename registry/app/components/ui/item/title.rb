# frozen_string_literal: true

# The name of the thing a row is about.
class UI::Item::Title < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("flex w-fit max-w-full items-center gap-2 text-sm leading-snug font-medium", @user_class),
      data: { slot: "item-title", **(@html_attrs[:data] || {}) } }
  end
end
