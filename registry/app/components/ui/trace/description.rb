# frozen_string_literal: true

# Secondary text after the title, such as "8 results" or "+48 -12". It does
# not truncate.
class UI::Trace::Description < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("shrink-0 text-xs text-muted-foreground/80", @user_class),
      data: { slot: "trace-description", **(@html_attrs[:data] || {}) } }
  end
end
