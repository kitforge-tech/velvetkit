# frozen_string_literal: true

# The icon slot of a line. Decorative, so it is hidden from a screen reader:
# the title is the line's name. Give it an icon by name, or put anything in
# it, such as a UI::Spinner for a line that is running.
class UI::Trace::Icon < UI::Base
  def initialize(name: nil, class: nil, **html_attrs)
    @name       = name
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("inline-flex size-4 shrink-0 items-center justify-center [&>svg]:size-4", @user_class),
      aria: { hidden: true, **(@html_attrs[:aria] || {}) },
      data: { slot: "trace-icon", **(@html_attrs[:data] || {}) } }
  end
end
