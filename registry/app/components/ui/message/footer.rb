# frozen_string_literal: true

# The actions or the time under a message. It sits at the end of the column
# on the person's turn and at the start on the agent's, because the column
# aligns it.
class UI::Message::Footer < UI::Base
  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn("flex items-center gap-1 text-xs text-muted-foreground", @user_class),
      data: { slot: "message-footer", **(@html_attrs[:data] || {}) } }
  end
end
