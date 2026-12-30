# frozen_string_literal: true

require "test_helper"

class UI::Base::SafeHrefTest < ActiveSupport::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  include UI::Base::SafeHref

  test "web, mailto, in-app and anchor addresses are links" do
    [ "https://example.org/a?b=c:d#e", "HTTP://example.org", "mailto:camp@example.org", "/events/1", "events/1",
      "../events", "?page=2", "#dates", "/a/b:c", "/search?q=café au lait" ].each do |url|
      assert_equal url, safe_href(url)
    end
  end

  test "any other kind of address is not a link" do
    [ "ftp://example.org", "tel:123", "data:text/plain,x", "javascript:void(0)", "JavaScript:void(0)", "file:///x",
      "//example.org/x", "/\\example.org" ].each do |url|
      assert_nil safe_href(url), url.inspect
    end
  end

  test "characters a browser ignores do not change the answer" do
    assert_nil safe_href(" java\nscript:void(0)")
    assert_nil safe_href("\u0001javascript:void(0)")
    assert_nil safe_href("java\xFFscript:void(0)")
    assert_nil safe_href("/\t/example.org")
    assert_equal "/events/1", safe_href(" /events/1\n")
  end

  test "no address is not a link" do
    assert_nil safe_href(nil)
    assert_nil safe_href(false)
    assert_nil safe_href("  ")
  end

  test "an address among the other attributes is left out" do
    assert_equal({ id: "a", "title" => "b" }, without_href({ id: "a", "title" => "b", href: "/x", "href" => "/y", "HREF" => "/z" }))
  end
end
