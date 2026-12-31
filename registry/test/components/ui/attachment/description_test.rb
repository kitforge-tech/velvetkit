# frozen_string_literal: true

require "test_helper"

class UI::Attachment::DescriptionTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_it_truncates_but_an_error_shows_all_of_its_text
    render_inline(UI::Attachment::Description.new) { "PDF, 2.4 MB" }
    classes = page.find("[data-slot='attachment-description']")[:class].split
    assert_includes classes, "truncate"
    assert_includes classes, "group-data-[state=error]/attachment:whitespace-normal"
  end
end
