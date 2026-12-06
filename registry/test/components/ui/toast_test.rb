# frozen_string_literal: true

require "test_helper"

class UI::ToastTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def toast_el
    page.find("[data-slot='toast']")
  end

  def test_renders_container
    render_inline(UI::Toast.new(title: "Saved"))
    assert toast_el.present?
  end

  def test_fill_mode_forwards_prevents_a_flash_before_removal
    # tw-animate-css's animate-in/animate-out default to fill-mode: none, so
    # without this the element snaps back to fully visible right as the exit
    # animation ends, a flicker just before the controller removes it.
    render_inline(UI::Toast.new(title: "x"))
    assert_includes toast_el[:class].split, "fill-mode-forwards"
  end

  def test_default_surface_is_neutral
    # Like Dialog/Sheet/Popover/Menu; the icon is muted.
    render_inline(UI::Toast.new(title: "x"))
    classes = toast_el[:class].split
    assert_includes classes, "bg-popover"
    assert_includes classes, "text-popover-foreground"
    assert_includes classes, "[&>svg]:text-muted-foreground"
  end

  def test_no_variant_draws_a_border
    # The toast stands off the page by its shadow and, for the coloured ones,
    # its fill; an outline around it is left out.
    %i[default success destructive warning info].each do |variant|
      render_inline(UI::Toast.new(title: "x", variant: variant))
      border = toast_el[:class].split.grep(/\A(dark:)?border/)
      assert_empty border, "#{variant} toast has #{border.inspect}"
    end
  end

  def test_each_coloured_variant_fills_the_whole_card
    { success: "bg-emerald-600", destructive: "bg-destructive", warning: "bg-amber-500", info: "bg-sky-600" }.each do |variant, fill|
      render_inline(UI::Toast.new(variant: variant, title: "x"))
      classes = toast_el[:class].split
      assert_includes classes, fill, "#{variant} isn't filled"
      refute_includes classes, "bg-popover", "#{variant} kept the neutral surface"
      refute_includes classes, "text-popover-foreground"
      assert classes.any? { |c| c.start_with?("text-") && c != "text-popover-foreground" }, "#{variant} has no text colour of its own"
      # The icon takes the text's colour, so no colour of its own.
      refute classes.any? { |c| c.start_with?("[&>svg]:text-") }
    end
  end

  def test_the_first_line_is_24px_with_the_icon_and_close_centred_on_it
    render_inline(UI::Toast.new(title: "Saved", description: "Your changes are in."))
    assert_includes toast_el[:class].split, "[&>svg]:mt-1"
    assert_selector "[data-ui--toast-target=title].leading-6"
    # A description alone gets the same first line.
    render_inline(UI::Toast.new(description: "Only this."))
    assert_selector "[data-ui--toast-target=description].first\\:py-0\\.5"
    assert_selector "button.-my-0\\.5"
  end

  def test_default_icon_per_variant
    { default: "svg[data-icon='info']", success: "svg[data-icon='circle-check']",
      destructive: "svg[data-icon='circle-alert']", warning: "svg[data-icon='circle-alert']",
      info: "svg[data-icon='info']" }.each do |variant, icon|
      render_inline(UI::Toast.new(variant: variant, title: "x"))
      assert_selector icon
    end
  end

  def test_icon_false_suppresses_icon
    render_inline(UI::Toast.new(title: "x", icon: false))
    refute_selector "[data-slot='toast'] > svg"
  end

  def test_icon_override
    render_inline(UI::Toast.new(title: "x", icon: "rocket"))
    assert_selector "[data-slot='toast'] > svg[data-icon='rocket']"
  end

  def test_title_renders
    render_inline(UI::Toast.new(title: "Saved"))
    assert_selector "[data-ui--toast-target='title']", text: "Saved"
  end

  def test_description_renders
    render_inline(UI::Toast.new(title: "Saved", description: "All set."))
    assert_selector "[data-ui--toast-target='description']", text: "All set."
  end

  def test_no_description_renders_no_description_node
    render_inline(UI::Toast.new(title: "Saved"))
    refute_selector "[data-ui--toast-target='description']"
  end

  def test_default_role_and_live_region
    render_inline(UI::Toast.new(title: "x"))
    assert_equal "status", toast_el["role"]
    assert_equal "polite", toast_el["aria-live"]
  end

  def test_destructive_role_and_live_region
    render_inline(UI::Toast.new(variant: :destructive, title: "x"))
    assert_equal "alert", toast_el["role"]
    assert_equal "assertive", toast_el["aria-live"]
  end

  def test_dismissible_by_default
    render_inline(UI::Toast.new(title: "x"))
    assert_selector "button[aria-label='Dismiss']"
  end

  def test_dismissible_false_hides_close_button
    render_inline(UI::Toast.new(title: "x", dismissible: false))
    refute_selector "button[aria-label='Dismiss']"
  end

  def test_close_button_wired_to_controller
    render_inline(UI::Toast.new(title: "x"))
    button = page.find("button[aria-label='Dismiss']")
    assert_includes button["data-action"], "click->ui--toast#dismiss"
  end

  def test_data_controller
    render_inline(UI::Toast.new(title: "x"))
    assert_equal "ui--toast", toast_el["data-controller"]
  end

  def test_default_duration_value_is_5_seconds_in_ms
    render_inline(UI::Toast.new(title: "x"))
    assert_equal "5000", toast_el["data-ui--toast-duration-value"]
  end

  def test_custom_duration_value_is_given_in_seconds
    render_inline(UI::Toast.new(title: "x", duration: 10))
    assert_equal "10000", toast_el["data-ui--toast-duration-value"]
  end

  def test_duration_accepts_an_active_support_duration
    render_inline(UI::Toast.new(title: "x", duration: 10.seconds))
    assert_equal "10000", toast_el["data-ui--toast-duration-value"]
  end

  def test_persistent_duration_value
    render_inline(UI::Toast.new(title: "x", duration: 0))
    assert_equal "0", toast_el["data-ui--toast-duration-value"]
  end

  def test_pause_and_resume_wired_on_hover
    render_inline(UI::Toast.new(title: "x"))
    action = toast_el["data-action"]
    assert_includes action, "mouseenter->ui--toast#pause"
    assert_includes action, "mouseleave->ui--toast#resume"
  end

  def test_initial_state_is_open
    render_inline(UI::Toast.new(title: "x"))
    assert_equal "open", toast_el["data-state"]
  end

  def test_renders_action_slot
    render_inline(UI::Toast.new(title: "x")) do |toast|
      toast.with_action { "Undo" }
    end
    assert_selector "[data-slot='toast'] div", text: "Undo"
  end

  def test_user_class_merge
    render_inline(UI::Toast.new(title: "x", class: "my-toast"))
    assert_includes toast_el[:class].split, "my-toast"
  end

  def test_html_attrs_passthrough
    render_inline(UI::Toast.new(title: "x", id: "my-id", data: { test_id: "t" }))
    assert_selector "[data-slot='toast']#my-id[data-test-id='t']"
  end
end
