# frozen_string_literal: true

# Secondary text after the title, such as "8 results" or "3 changes". It
# does not truncate: a long one wraps in half of the line.
class UI::Trace::Description < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("max-w-1/2 shrink-0 text-xs whitespace-normal text-muted-foreground [overflow-wrap:anywhere]", @user_class),
      data: { slot: "trace-description", **(@html_attrs[:data] || {}) } }
  end
end
