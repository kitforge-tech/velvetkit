# frozen_string_literal: true

# The box a person types a message to the agent in: a form with a text box that
# grows, a row of tools and a send button.
#
#   <%= render(UI::PromptInput.new(url: messages_path, status: "ready")) do |input| %>
#     <%= render(UI::PromptInput::Textarea.new(placeholder: "Ask the agent")) %>
#     <% input.with_submit %>
#   <% end %>
#
# Enter sends and Shift+Enter starts a new line. A key that ends an input
# method composition (Japanese, Chinese, Korean) does not send. The form is a
# normal form: your app handles the post, and it works with Turbo.
#
# With Turbo the box empties when the message is sent, and what the person
# types next stays. If the send fails, the message goes back in the box. Both
# are true only while the same form stays on the page (see "Keep the form").
#
# `status:` is the state of the chat, with the names the AI SDK uses: `ready`,
# `submitted` (waiting for the first token), `streaming` or `error`. While it
# is `submitted` or `streaming`, Enter does nothing and the send button is
# Stop (see UI::PromptInput::Submit). `error` gives the box a red border: say
# what went wrong in words above it. To set the status again, change
# `data-ui--prompt-input-status-value` on the form.
#
# Put buttons for files, agents or models in the `tools` slot. Each needs an
# `aria-label`.
#
# Keep the form
#
# The text is only in the page. The person loses it when your app puts a new
# form in place of the old one, or resets it. These do that: a Turbo Stream
# `replace` or `update` of the form or of a box around it, a Turbo Frame that
# holds the form, a redirect, a morph refresh, and a page sent with status 422.
#
# So add the messages with Turbo Streams, keep the form, and change only its
# status. Give the form an id (`id: "chat-form"`) and add one stream action to
# your JavaScript, after the import of Turbo:
#
#   Turbo.StreamActions.prompt_status = function () {
#     this.targetElements.forEach((form) => {
#       form.setAttribute("data-ui--prompt-input-status-value", this.getAttribute("status"))
#     })
#   }
#
# Answer the post with a stream, in create.turbo_stream.erb:
#
#   <%= turbo_stream.append "messages", @message %>
#   <%= turbo_stream_action_tag :prompt_status, target: "chat-form", status: "submitted" %>
#
# When the reply ends, set the status back from your job:
#
#   Turbo::StreamsChannel.broadcast_action_to @chat, action: :prompt_status,
#     target: "chat-form", attributes: { status: "ready" }
#
# If you answer a refused message with a page, that page has a new form. Give
# the text back with `value:`. Text typed during the wait is still lost.
#
#   # In the controller
#   render :show, status: 422
#
#   # In the form
#   <%= render(UI::PromptInput::Textarea.new(value: params[:message])) %>
class UI::PromptInput < UI::Base
  STATUSES = %w[ready submitted streaming error].freeze

  CLASSES = "group/prompt-input flex w-full min-w-0 flex-col rounded-xl border border-input bg-background " \
            "ring-offset-background transition-all has-[textarea:focus]:ring-2 has-[textarea:focus]:ring-primary " \
            "has-[textarea:focus]:ring-offset-1 data-[status=error]:border-destructive/50"

  renders_one :tools, UI::PromptInput::Tools
  renders_one :submit, ->(**opts) { UI::PromptInput::Submit.new(status: @status, **opts) }

  def initialize(url: nil, method: :post, status: "ready", class: nil, **html_attrs)
    @url        = url
    @method     = method
    @status     = STATUSES.include?(status.to_s) ? status.to_s : "ready"
    @user_class = binding.local_variable_get(:class)
    @html_attrs = html_attrs
  end

  ACTIONS = "turbo:submit-start->ui--prompt-input#started turbo:submit-end->ui--prompt-input#reset submit->ui--prompt-input#guard " \
            "turbo:morph-element->ui--prompt-input#sync"

  def root_attrs
    data = @html_attrs[:data] || {}
    { **@html_attrs.except(:data), class: cn(CLASSES, @user_class),
      data: { **data, slot: "prompt-input", status: @status, controller: "ui--prompt-input",
              "ui--prompt-input-status-value": @status,
              action: [ ACTIONS, data[:action] ].compact.join(" ") } }
  end

  # form_with only keeps class, id and data from its own options. Everything
  # else (aria-label, onsubmit) has to go in through `html:`.
  def form_options
    attrs = root_attrs
    { url: @url, method: @method, class: attrs[:class], data: attrs[:data],
      html: attrs.except(:class, :data) }
  end
end
