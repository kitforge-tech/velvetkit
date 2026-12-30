# frozen_string_literal: true

require "test_helper"

class UI::PromptInputTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_input(status: "ready", **opts)
    render_inline(UI::PromptInput.new(url: "/messages", status: status, **opts)) do |input|
      input.with_tools { "TOOLS" }
      input.with_submit
      vc_test_controller.view_context.render(UI::PromptInput::Textarea.new)
    end
  end

  def test_renders_a_form_with_the_controller
    render_input
    form = page.find("form[data-slot='prompt-input']")
    assert_equal "/messages", form[:action]
    assert_equal "post", form[:method]
    assert_equal "ui--prompt-input", form["data-controller"]
    assert_equal "ready", form["data-status"]
    assert_equal "ready", form["data-ui--prompt-input-status-value"]
    assert_includes form[:class].split, "group/prompt-input"
  end

  def test_unknown_status_falls_back_to_ready
    render_input(status: "weird")
    assert_equal "ready", page.find("form")["data-status"]
  end

  def test_textarea_has_a_label_and_a_name
    render_input
    box = page.find("textarea[data-slot='prompt-input-textarea']")
    assert_equal "Message", box["aria-label"]
    assert_equal "message", box[:name]
    assert_equal "ui--prompt-input#sync", box["data-action"][/input->(\S+)/, 1]
  end

  def test_tools_slot_renders_before_the_submit_button
    render_input
    assert_equal "TOOLS", page.find("[data-slot='prompt-input-tools']").text
  end

  def test_submit_sends_when_ready
    render_input
    button = page.find("[data-slot='prompt-input-submit']")
    assert_equal "submit", button[:type]
    assert_equal "Send", button["aria-label"]
  end

  def test_submit_is_stop_while_the_agent_works
    %w[submitted streaming].each do |status|
      render_input(status: status)
      button = page.find("[data-slot='prompt-input-submit']")
      assert_equal "button", button[:type], status
      assert_equal "Stop", button["aria-label"], status
    end
  end

  def test_an_error_leaves_the_button_as_send
    render_input(status: "error")
    assert_equal "Send", page.find("[data-slot='prompt-input-submit']")["aria-label"]
  end

  def test_labels_can_be_changed
    render_inline(UI::PromptInput.new(url: "/m")) do |input|
      input.with_submit(send_label: "Envoyer", stop_label: "Arrêter")
    end
    button = page.find("[data-slot='prompt-input-submit']")
    assert_equal "Envoyer", button["aria-label"]
    assert_equal "Arrêter", button["data-stop-label"]
  end

  def test_class_and_data_pass_through
    render_input(class: "max-w-xl", data: { testid: "box" })
    form = page.find("form")
    assert_includes form[:class].split, "max-w-xl"
    assert_equal "box", form["data-testid"]
    assert_equal "ui--prompt-input", form["data-controller"]
  end

  def test_other_attributes_reach_the_form
    render_input("aria-label": "Chat", id: "chat-form", data: { action: "submit->x#y" })
    form = page.find("form")
    assert_equal "Chat", form["aria-label"]
    assert_equal "chat-form", form[:id]
    assert_includes form["data-action"], "ui--prompt-input#guard"
    assert_includes form["data-action"], "submit->x#y"
  end

  def test_labels_come_from_the_locale_file
    enforced = I18n.enforce_available_locales
    I18n.enforce_available_locales = false
    root = UI::PromptInput.name.split("::").first.downcase.to_sym
    I18n.backend.store_translations(:fr, root => { prompt_input: { label: "Votre message", placeholder: "Écrivez", send: "Envoyer", stop: "Arrêter" } })
    I18n.with_locale(:fr) do
      render_inline(UI::PromptInput.new(url: "/m")) do |input|
        input.with_submit
        vc_test_controller.view_context.render(UI::PromptInput::Textarea.new)
      end
      box = page.find("textarea")
      assert_equal "Votre message", box["aria-label"]
      assert_equal "Écrivez", box[:placeholder]
      assert_equal "Envoyer", page.find("[data-slot='prompt-input-submit']")["aria-label"]
    end
  ensure
    I18n.enforce_available_locales = enforced
  end

  def test_an_error_has_a_destructive_border
    render_input(status: "error")
    form = page.find("form")
    assert_equal "error", form["data-status"]
    assert_includes form[:class].split, "data-[status=error]:border-destructive/50"
  end

  def test_the_controller_hears_the_start_and_the_end_of_a_send
    render_input
    actions = page.find("form")["data-action"].split
    assert_includes actions, "turbo:submit-start->ui--prompt-input#started"
    assert_includes actions, "turbo:submit-end->ui--prompt-input#reset"
  end

  def test_the_controller_sets_the_button_again_after_a_morph
    render_input
    assert_includes page.find("form")["data-action"].split, "turbo:morph-element->ui--prompt-input#sync"
  end

  def test_value_gives_the_text_back
    render_inline(UI::PromptInput::Textarea.new(value: "first <b>"))
    assert_equal "first <b>", page.find("textarea").value
  end
end
