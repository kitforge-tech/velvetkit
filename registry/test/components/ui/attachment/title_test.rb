# frozen_string_literal: true

require "test_helper"

class UI::Attachment::TitleTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def test_it_truncates_and_shimmers_while_the_file_uploads_or_processes
    render_inline(UI::Attachment::Title.new) { "a.pdf" }
    classes = page.find("[data-slot='attachment-title']")[:class].split
    assert_includes classes, "truncate"
    %w[uploading processing].each do |state|
      assert_includes classes, "group-data-[state=#{state}]/attachment:animate-[velvetkit-shimmer_2s_linear_infinite]"
      assert_includes classes, "group-data-[state=#{state}]/attachment:motion-reduce:animate-none"
    end
  end

  # Tailwind finds a class by reading the file, so each must be there whole.
  def test_every_class_is_written_out_in_the_source
    source = File.read(Object.const_source_location(UI::Attachment::Title.name).first)
    UI::Attachment::Title::SHIMMER.split.each { |name| assert_includes source, name }
  end
end
