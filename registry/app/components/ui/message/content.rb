# frozen_string_literal: true

# The column inside a UI::Message: the bubble or the reply, and the footer
# under it. On the person's turn it hugs the end and stops short of the full
# row; the agent's reply fills the row. Long words and addresses wrap, and wide
# content such as a UI::CodeBlock scrolls inside the column.
class UI::Message::Content < UI::Base
  CLASSES = "flex min-w-0 flex-1 flex-col items-start gap-1 [:where(&>*)]:max-w-full [overflow-wrap:anywhere] " \
            "group-data-[align=end]/message:max-w-[85%] group-data-[align=end]/message:flex-none " \
            "group-data-[align=end]/message:items-end"

  renders_one :footer, UI::Message::Footer

  def initialize(class: nil, **html_attrs)
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def root_attrs
    { **@html_attrs, class: cn(CLASSES, @user_class),
      data: { slot: "message-content", **(@html_attrs[:data] || {}) } }
  end
end
