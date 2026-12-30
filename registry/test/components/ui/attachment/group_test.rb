# frozen_string_literal: true

require "test_helper"

class UI::Attachment::GroupTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_the_row_has_room_for_the_focus_ring
    render_inline(UI::Attachment::Group.new) { "x" }
    group = page.find("[data-slot='attachment-group'][role='group']")
    assert_equal "Attachments", group["aria-label"]
    assert_includes group.find("> div")[:class].split, "p-1"
  end
end
