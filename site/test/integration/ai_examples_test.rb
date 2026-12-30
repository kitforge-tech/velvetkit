require "test_helper"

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
end
