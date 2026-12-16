# frozen_string_literal: true

require "test_helper"

class UI::CodeBlock::ContentTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_is_a_pre_with_code_that_reads_left_to_right_and_can_be_focused
    render_inline(UI::CodeBlock::Content.new(language: "ruby")) { "puts 1" }
    pre = page.find("pre[data-slot='code-block-content']")
    assert_equal "ltr", pre[:dir]
    assert_equal "0", pre[:tabindex]
    assert_equal "ruby", pre["data-language"]
    assert_equal "puts 1", pre.find("code").text
    assert_equal "content", pre["data-ui--code-block-target"]
    assert_includes pre[:class].split, "whitespace-pre"
  end

  def test_wrap_and_focusable_options
    render_inline(UI::CodeBlock::Content.new(wrap: true, focusable: false)) { "x" }
    pre = page.find("pre")
    assert_nil pre[:tabindex]
    assert_includes pre[:class].split, "whitespace-pre-wrap"
    assert_equal "true", pre["data-wrap"]
  end

  def test_plain_text_is_escaped_and_html_safe_text_is_kept
    render_inline(UI::CodeBlock::Content.new) { "<script>x</script>" }
    assert_no_selector "script"
    assert_equal "<script>x</script>", page.find("code").text
    render_inline(UI::CodeBlock::Content.new) { '<span class="k">def</span> x'.html_safe }
    assert page.has_css?("code span.k", text: "def")
  end
end
