# frozen_string_literal: true

# A line under the title: the type and size ("PDF, 2.4 MB"), the progress
# ("Uploading, 64%") or why it failed ("Too large. Use a file under 10 MB."),
# which wraps so that all of it shows. Write the state here in words: the colour
# of an error is not enough on its own, and `state` adds no ARIA.
class UI::Attachment::Description < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.span(content, **@html_attrs,
             class: cn("truncate text-xs text-muted-foreground group-data-[state=error]/attachment:text-destructive " \
                       "group-data-[state=error]/attachment:whitespace-normal group-data-[state=error]/attachment:[overflow-wrap:anywhere]", @user_class),
             data: { slot: "attachment-description", **(@html_attrs[:data] || {}) })
  end
end
