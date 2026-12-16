# frozen_string_literal: true

# Buttons or a menu at the end of a row.
class UI::Item::Actions < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("flex items-center gap-2", @user_class),
      data: { slot: "item-actions", **(@html_attrs[:data] || {}) } }
  end
end
