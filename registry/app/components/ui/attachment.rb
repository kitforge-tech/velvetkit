# frozen_string_literal: true

# A file attached to a message: a small card with its icon or picture, its
# name, a line about it and buttons.
#
#   <%= render(UI::Attachment.new) do %>
#     <%= render(UI::Attachment::Media.new) { render(UI::Icon.new(name: "file-text")) } %>
#     <%= render(UI::Attachment::Content.new) do %>
#       <%= render(UI::Attachment::Title.new) { "sales-dashboard.pdf" } %>
#       <%= render(UI::Attachment::Description.new) { "PDF · 2.4 MB" } %>
#     <% end %>
#     <%= render(UI::Attachment::Actions.new) do %>
#       <%= render(UI::Attachment::Action.new(label: "Remove sales-dashboard.pdf")) %>
#     <% end %>
#   <% end %>
#
# `state:` is where the upload is: `:done` (the default), `:uploading`,
# `:processing` or `:error`. It changes the look and sets `data-state`; it adds
# no ARIA. Say it in the description as well: "Uploading · 64%", "Couldn't
# upload. 10 MB at most." To tell a screen reader when an upload ends, put a
# polite live region (`role="status"`) in your page and write the file name in it.
#
# `size:` is `:default` or `:sm`. Put several in a UI::Attachment::Group.
class UI::Attachment < UI::Base
  STATES = %i[done uploading processing error].freeze
  SIZES  = %i[default sm].freeze

  variants(
    base: "group/attachment relative flex w-full min-w-0 items-center gap-3 rounded-lg border bg-background text-foreground " \
          "has-[[data-slot=attachment-action]:focus]:ring-2 has-[[data-slot=attachment-action]:focus]:ring-primary " \
          "has-[[data-slot=attachment-action]:focus]:ring-offset-1 ring-offset-background",
    variants: {
      size: {
        default: "p-2",
        sm:      "gap-2 p-1.5"
      },
      state: {
        done:       "",
        uploading:  "",
        processing: "",
        error:      "border-destructive/50"
      }
    },
    defaults: { size: :default, state: :done }
  )

  def initialize(state: :done, size: :default, class: nil, **html_attrs)
    @state      = STATES.include?(state&.to_sym) ? state.to_sym : :done
    @size       = SIZES.include?(size&.to_sym) ? size.to_sym : :default
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  def call
    tag.div(content, **@html_attrs, class: cn(variant_classes(size: @size, state: @state), @user_class),
                     data: { slot: "attachment", state: @state, size: @size, **(@html_attrs[:data] || {}) })
  end
end
