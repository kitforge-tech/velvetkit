# frozen_string_literal: true

require "test_helper"

class UI::CodeBlockTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def view = vc_test_controller.view_context

  def test_renders_a_framed_block_with_the_controller
    render_inline(UI::CodeBlock.new(class: "my-2")) { "x" }
    node = page.find("[data-slot='code-block']")
    assert_equal "ui--code-block", node["data-controller"]
    classes = node[:class].split
    assert_includes classes, "group/code-block"
    assert_includes classes, "my-2"
  end

  def test_a_whole_block
    render_inline(UI::CodeBlock.new) do
      view.safe_join([
        view.render(UI::CodeBlock::Header.new) do
          view.safe_join([
            view.render(UI::CodeBlock::Title.new) { "Terminal" },
            view.render(UI::CodeBlock::Actions.new) { view.render(UI::CodeBlock::CopyButton.new) }
          ])
        end,
        view.render(UI::CodeBlock::Content.new(language: "bash")) { "bin/rails server" }
      ])
    end
    assert_equal "Terminal", page.find("[data-slot='code-block-title']").text
    assert_equal "bin/rails server", page.find("pre code").text
    assert page.has_css?("[data-slot='code-block-header'] [data-slot='code-block-actions'] button")
  end

  def test_part_slots_and_class_passthrough
    { UI::CodeBlock::Header => "code-block-header", UI::CodeBlock::Title => "code-block-title",
      UI::CodeBlock::Actions => "code-block-actions" }.each do |klass, slot|
      render_inline(klass.new(class: "extra")) { "x" }
      node = page.find("[data-slot='#{slot}']")
      assert_includes node[:class].split, "extra", slot
    end
  end

  def test_the_frame_shows_a_ring_when_the_code_has_the_focus
    render_inline(UI::CodeBlock.new) { "x" }
    classes = page.find("[data-slot='code-block']")[:class].split
    assert_includes classes, "has-[[data-slot=code-block-content]:focus]:ring-2"
    assert_includes classes, "has-[[data-slot=code-block-content]:focus]:ring-primary"
  end

  def test_it_is_as_wide_as_its_column_and_no_wider
    render_inline(UI::CodeBlock.new(class: "max-w-xl")) { "x" }
    classes = page.find("[data-slot='code-block']")[:class].split
    assert_includes classes, "w-full"
    assert_includes classes, "min-w-0"
  end

  def test_a_long_title_ends_with_an_ellipsis
    render_inline(UI::CodeBlock::Title.new) { "x" }
    classes = page.find("[data-slot='code-block-title']")[:class].split
    assert_includes classes, "truncate"
    # A flex box cuts its text with no ellipsis.
    refute_includes classes, "flex"
  end
end
