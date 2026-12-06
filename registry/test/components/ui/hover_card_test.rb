# frozen_string_literal: true

require "test_helper"

class UI::HoverCardTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_card(card: {}, content: {})
    render_inline(UI::HoverCard.new(**card)) do |c|
      c.with_trigger { "@maya" }
      c.with_content(**content) { "Maya, designer" }
    end
  end

  def test_renders_the_trigger_and_hidden_content
    render_card
    assert_selector "[data-slot='hover-card'][data-controller='ui--hover-card']"
    assert_text "@maya"
    assert_selector "[data-slot='hover-card-content'][hidden]", text: "Maya, designer", visible: :all
  end

  def test_trigger_and_content_are_targets
    render_card
    assert_selector "[data-ui--hover-card-target='trigger']", text: "@maya"
    assert_selector "[data-ui--hover-card-target='content']", visible: :all
  end

  def test_delays_default_to_700_and_300
    render_card
    assert_selector "[data-ui--hover-card-open-delay-value='700'][data-ui--hover-card-close-delay-value='300']"
  end

  def test_delays_can_be_set
    render_card(card: { open_delay: 100, close_delay: 50 })
    assert_selector "[data-ui--hover-card-open-delay-value='100'][data-ui--hover-card-close-delay-value='50']"
  end

  def test_pointer_and_focus_are_heard_on_the_root
    render_card
    action = page.find("[data-slot='hover-card']")["data-action"]
    %w[pointerenter->ui--hover-card#enter pointerleave->ui--hover-card#leave
       focusin->ui--hover-card#enter focusout->ui--hover-card#leave keydown.esc->ui--hover-card#escape].each do |part|
      assert_includes action, part
    end
  end

  def test_class_and_attribute_passthrough
    render_inline(UI::HoverCard.new(class: "mx-2", id: "card", data: { action: "x->y#z" })) do |c|
      c.with_trigger { "t" }
      c.with_content { "c" }
    end
    assert_selector "#card.mx-2.inline-block"
    assert_includes page.find("#card")["data-action"], "x->y#z"
    assert_includes page.find("#card")["data-action"], "pointerenter->ui--hover-card#enter"
  end

  def test_trigger_and_content_ids_share_the_card_id
    render_inline(UI::HoverCard.new(id: "card")) do |c|
      c.with_trigger { "t" }
      c.with_content { "c" }
    end
    assert_selector "[id='ui-hover-card-trigger-card']"
    assert_selector "[id='ui-hover-card-content-card']", visible: :all
  end
end
