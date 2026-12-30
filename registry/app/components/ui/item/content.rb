# frozen_string_literal: true

# The title and description of a row. It takes the room the media and actions leave.
class UI::Item::Content < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("flex min-w-0 flex-1 flex-col gap-1 [overflow-wrap:anywhere]", @user_class),
      data: { slot: "item-content", **(@html_attrs[:data] || {}) } }
  end
end
