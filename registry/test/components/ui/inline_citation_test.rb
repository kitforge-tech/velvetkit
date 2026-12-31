# frozen_string_literal: true

require "test_helper"

class UI::InlineCitationTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def cite(**opts)
    render_inline(UI::InlineCitation.new(url: "https://www.example.org/camp?x=1", **opts))
  end

  def test_the_chip_is_a_link_that_shows_the_site_name
    cite(title: "Spring Camp")
    link = page.find("a[data-slot='inline-citation']", visible: :all)
    assert_equal "https://www.example.org/camp?x=1", link[:href]
    assert_equal "_blank", link[:target]
    assert_includes link[:rel], "noopener"
    assert_includes link[:rel], "noreferrer"
    assert_includes link.text(:all), "example.org"
    refute_includes link.text(:all).sub("(opens in a new tab)", ""), "www."
  end

  def test_a_screen_reader_hears_that_it_opens_a_new_tab
    cite
    assert_includes page.find("a[data-slot='inline-citation'] .sr-only", visible: :all).text(:all), "opens in a new tab"
  end

  def test_the_card_has_title_description_quote_and_address
    cite(title: "Spring Camp", description: "Dates and places.", quote: "Runs for three days.")
    card = page.find("[data-slot='inline-citation-card']", visible: :all)
    assert_includes card.text(:all), "Spring Camp"
    assert_includes card.text(:all), "Dates and places."
    assert card.has_css?("blockquote", visible: :all)
    assert_includes card.text(:all), "https://www.example.org/camp?x=1"
  end

  def test_the_card_title_falls_back_to_the_site_name
    cite
    assert_equal "example.org", page.find("[data-slot='inline-citation-card'] p.font-medium", visible: :all).text(:all)
  end

  def test_no_quote_or_description_means_no_empty_blocks
    cite(title: "T")
    card = page.find("[data-slot='inline-citation-card']", visible: :all)
    assert_not card.has_css?("blockquote", visible: :all)
  end

  def test_an_address_that_is_not_http_is_not_a_link
    [ "javascript:alert(1)", "data:text/html,x", "ftp://example.org/a", "not a url", "//example.org/x" ].each do |bad|
      render_inline(UI::InlineCitation.new(url: bad, title: "T"))
      assert_no_selector "a[href]", visible: :all
      assert page.has_css?("span[data-slot='inline-citation']", visible: :all), bad
    end
  end

  def test_text_from_a_model_is_escaped
    cite(title: "<script>x</script>", description: "<b>d</b>")
    assert_no_selector "script", visible: :all
    assert_no_selector "[data-slot='inline-citation-card'] b", visible: :all
  end

  def test_class_passes_to_the_chip
    cite(class: "ms-2")
    assert_includes page.find("a[data-slot='inline-citation']", visible: :all)[:class].split, "ms-2"
  end

  def test_a_source_is_a_web_page
    [ "mailto:camp@example.org", "/events/1", "#dates" ].each do |other|
      render_inline(UI::InlineCitation.new(url: other, title: "T"))
      assert_no_selector "a[href]", visible: :all
    end
  end

  def test_nothing_follows_the_chip_so_a_full_stop_can
    html = vc_test_controller.view_context.render(UI::InlineCitation.new(url: "https://example.org", title: "T"))
    assert_equal html.rstrip, html
  end

  def test_a_long_site_name_ends_with_an_ellipsis
    cite
    link = page.find("a[data-slot='inline-citation']", visible: :all)
    assert_includes link[:class].split, "max-w-full"
    assert_equal "example.org", link.find("span.truncate", visible: :all).text(:all)
  end

  def test_only_the_url_gives_the_address
    [ { href: "/other" }, { "href" => "/other" } ].each do |attrs|
      render_inline(UI::InlineCitation.new(url: "https://example.org/camp", **attrs))
      assert_equal "https://example.org/camp", page.find("a[data-slot='inline-citation']", visible: :all)[:href]
      assert_not_includes rendered_content, "/other"
      render_inline(UI::InlineCitation.new(url: "not a web address", **attrs))
      assert_no_selector "[href]", visible: :all
    end
  end
end
