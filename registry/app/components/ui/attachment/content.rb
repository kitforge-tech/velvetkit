# frozen_string_literal: true

# Holds the title and description of an attachment.
class UI::Attachment::Content < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs, class: cn("flex min-w-0 flex-1 flex-col", @user_class),
                     data: { slot: "attachment-content", **(@html_attrs[:data] || {}) })
  end
end
