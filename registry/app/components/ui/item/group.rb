# frozen_string_literal: true

# Rows one under another. Put a UI::Item::Separator between them for lines.
class UI::Item::Group < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("flex w-full flex-col", @user_class),
      data: { slot: "item-group", **(@html_attrs[:data] || {}) } }
  end
end
