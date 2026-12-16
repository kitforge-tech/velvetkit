# frozen_string_literal: true

# Bubbles that follow one another from the same sender, close together. Set
# `align:` on each bubble, not on the group.
class UI::Bubble::Group < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("flex w-full min-w-0 flex-col gap-0.5", @user_class),
      data: { slot: "bubble-group", **(@html_attrs[:data] || {}) } }
  end
end
