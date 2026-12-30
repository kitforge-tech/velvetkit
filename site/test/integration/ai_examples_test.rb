require "test_helper"
require "action_view/testing/resolvers"

# The examples of the AI components, as the docs and Lookbook show them.
class AiExamplesTest < ActionDispatch::IntegrationTest
  test "the message scroller playground shows from 1 to 50 messages" do
    { "0" => 1, "-3" => 1, "x" => 1, "7" => 7, "5000" => 50 }.each do |count, shown|
      get "/lookbook/preview/ui/message_scroller/playground", params: { count: count }
      assert_response :success
      assert_select "[data-slot=message]", shown, "count=#{count}"
    end
  end

  test "the prompt input playground has a text box" do
    get "/lookbook/preview/ui/prompt_input/playground", params: { status: "error", placeholder: "Write here" }
    assert_select "form[data-status=error] textarea[placeholder='Write here']", 1
  end

  test "the questionnaire is a Rails form with no answer chosen" do
    get component_path("radio_group")
    assert_select "form:has(input[name=answer])" do
      assert_select "input[type=radio][name=answer]", 3
      assert_select "input[type=radio][checked]", 0
    end
    assert_includes Velvetkit::Reference.new("radio_group").examples.find { _1.key == "questionnaire" }.source, "form_with("
  end

  test "suggestions outside the form come after its message box" do
    get component_path("suggestion")
    fields = css_select("#chat textarea[name=message], [data-slot=suggestion][form=chat]")
    assert_operator fields.size, :>, 1
    assert_equal "textarea", fields.first.name
  end

  test "the context chips have a visible label" do
    get component_path("badge")
    assert_select "[role=group][aria-labelledby=context-label] #context-label", text: "The assistant can see:"
  end

  test "the confirmation shows all of its text" do
    get component_path("item")
    assert_select "[data-slot=item-description].line-clamp-none", text: /Asha Rao, Daniel Kim and Meera Shah/
  end

  test "each state of a turn has an example" do
    { "message" => [ "Looking at the volunteer list", "You stopped this reply.", "The assistant could not finish this reply." ],
      "item" => [ "You approved 3 volunteers. The emails are on their way.", "You said no. Nothing was sent." ],
      "prompt_input" => [ "The assistant could not answer. Your message is still here. Send it again." ] }.each do |name, texts|
      get component_path(name)
      texts.each { |text| assert_select "[role=status]", text: /#{Regexp.escape(text)}/ }
    end
  end

  test "a step that has not started has an empty circle" do
    get component_path("trace")
    assert_select "[data-slot=trace-line][data-status=pending]", minimum: 2
    assert_select "[data-slot=trace-line][data-status=pending] svg:not([data-icon=circle])", 0
  end

  test "retry is offered only for an upload that can work" do
    get component_path("attachment")
    assert_select "[data-slot=attachment][data-state=error]", 2
    assert_select "[data-slot=attachment]", text: /Too large. Use a file under 10 MB./ do
      assert_select "button[aria-label^=Retry]", 0
    end
  end

  test "the guide shows one full turn and how to treat a model's text" do
    get doc_path("ai_components")
    %w[bubble trace inline-citation item prompt-input].each { |slot| assert_select "[data-slot=#{slot}]", minimum: 1 }
    assert_select "h2#model-text", text: "Text from a model"
    get llms_full_path
    assert_includes response.body, "## Text from a model"
  end

  test "the questionnaire needs an answer to send, and skip does not send" do
    get component_path("radio_group")
    assert_select "form:has(input[name=answer])" do
      assert_select "input[type=radio][name=answer][required]", 3
      assert_select "button[type=button]", text: "Skip"
      assert_select "button[type=submit]", text: "Send answer"
    end
  end

  test "the working example has an empty box" do
    get "/lookbook/preview/ui/prompt_input/working"
    assert_equal "", css_select("textarea").text.strip
  end

  test "the code for a model's text keeps named tags and only the address of a link" do
    code = Rails.root.join("app/views/docs/snippets/model_text.html.erb.txt").read
    html = %(<p id="a">Hi</p><a class="fixed" style="top:0" title="b" href="https://example.org/camp">camp</a><img src="https://example.org/a.png">)
    shown = ApplicationController.render(inline: code.gsub("html,", "local_assigns[:html],"), locals: { html: html }, layout: false)
    assert_equal %(<p>Hi</p><a href="https://example.org/camp">camp</a>), shown.strip

    get doc_path("ai_components")
    assert_select "code", text: /sanitize html,\s+tags:/
    assert_select "a[href='#{component_path("prompt_input", anchor: "notes")}']"
    get llms_full_path
    assert_includes response.body, code
  end

  # The code in the notes of Prompt Input. test/ux/ai_check.mjs runs its
  # JavaScript in a browser with the same stream.
  test "the stream in the prompt input notes adds a message and sets the status" do
    code = Velvetkit::Reference.new("prompt_input").notes.lines.grep(/<%= turbo_stream/).map(&:strip).join("\n")
    message = Class.new { def to_partial_path = "messages/message" }.new
    paths = ActionView::FixtureResolver.new("messages/_message.html.erb" => "<p>first</p>")
    view = ApplicationController.new.tap { |controller| controller.request = ActionDispatch::TestRequest.create }.view_context
    view.lookup_context.prepend_view_paths([ paths ])
    view.instance_variable_set(:@message, message)
    streams = Nokogiri::HTML5.fragment(view.render(inline: code)).css("turbo-stream")

    assert_equal %w[append prompt_status], streams.pluck("action")
    assert_equal %w[messages chat-form], streams.pluck("target")
    assert_equal "submitted", streams.last["status"]
  end

  test "the text box in the prompt input notes gives the sent text back" do
    code = Velvetkit::Reference.new("prompt_input").notes[/<%= render\(UI::PromptInput::Textarea\.new\(value: .*?%>/]
    { { message: "first <b>" } => "first <b>", {} => "" }.each do |params, text|
      view = ApplicationController.new.tap { |controller| controller.request = ActionDispatch::TestRequest.create }.view_context
      view.controller.params = ActionController::Parameters.new(params)
      assert_equal text, Nokogiri::HTML5.fragment(view.render(inline: code)).at_css("textarea").text.strip
    end
  end
end
