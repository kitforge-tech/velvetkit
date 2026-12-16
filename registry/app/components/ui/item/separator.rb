# frozen_string_literal: true

# A line between the rows of a UI::Item::Group.
class UI::Item::Separator < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("my-0 w-full border-0 border-t border-border", @user_class),
      data: { slot: "item-separator", **(@html_attrs[:data] || {}) } }
  end
end
