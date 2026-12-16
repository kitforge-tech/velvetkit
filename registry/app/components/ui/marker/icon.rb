# frozen_string_literal: true

# The icon at the start of a UI::Marker. Decorative, so a screen reader skips
# it and reads the text. Give it an icon by name, or put anything in it, such
# as a UI::Spinner.
class UI::Marker::Icon < UI::Base
  def initialize(name: nil, class: nil, **html_attrs)
    @name       = name
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.span(**@html_attrs, class: cn("inline-flex size-4 shrink-0 items-center justify-center [&>svg]:size-4", @user_class),
                            aria: { hidden: true, **(@html_attrs[:aria] || {}) },
                            data: { slot: "marker-icon", **(@html_attrs[:data] || {}) }) do
      @name ? render(UI::Icon.new(name: @name, size: :sm)) : content
    end
  end
end
