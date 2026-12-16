# frozen_string_literal: true

# Secondary text under the title, two lines at most.
class UI::Item::Description < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("line-clamp-2 text-sm leading-normal font-normal text-balance text-muted-foreground [&>a]:underline [&>a]:underline-offset-4 [&>a:hover]:text-primary", @user_class),
      data: { slot: "item-description", **(@html_attrs[:data] || {}) } }
  end
end
