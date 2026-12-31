# frozen_string_literal: true

require "test_helper"

class UI::ProgressTest < ViewComponent::TestCase
  def setup_fixtures(*); end
  def teardown_fixtures(*); end

  def render_progress(**opts) = render_inline(UI::Progress.new(**opts))

  def test_renders_a_progressbar_filled_to_its_value
    render_progress(value: 40)
    assert_selector "[data-slot='progress'][data-controller='ui--progress']"
    assert_selector "[role='progressbar'][aria-valuemin='0'][aria-valuemax='100'][aria-valuenow='40'][aria-valuetext='40%']"
    assert_selector "[data-slot='progress-indicator'][style='width: 40%']"
  end

  def test_scales_to_max_and_says_it_with_value_text
    render_progress(value: 3, max: 12, value_text: "%{value} of %{max} files", show_value: true)
    assert_selector "[role='progressbar'][aria-valuenow='3'][aria-valuemax='12'][aria-valuetext='3 of 12 files']"
    assert_selector "[data-slot='progress-indicator'][style='width: 25%']"
    assert_selector "[data-ui--progress-target='text']", text: "3 of 12 files"
    assert_selector "[data-ui--progress-format-value='%{value} of %{max} files']"
  end

  def test_rounds_down_so_it_never_says_done_too_early
    render_progress(value: 99.7)
    assert_selector "[role='progressbar'][aria-valuetext='99%']"
    assert_selector "[data-slot='progress-indicator'][style='width: 99%']"
  end

  def test_keeps_the_value_inside_the_bar
    render_progress(value: 150)
    assert_selector "[role='progressbar'][aria-valuenow='100'][data-state='complete']"
    render_progress(value: -5)
    assert_selector "[role='progressbar'][aria-valuenow='0'][data-state='loading']"
  end

  def test_is_busy_until_complete
    render_progress(value: 50)
    assert_selector "[role='progressbar'][aria-busy='true'][data-state='loading']"
    render_progress(value: 100)
    assert_selector "[role='progressbar'][data-state='complete']"
    assert_no_selector "[aria-busy]"
  end

  def test_with_no_value_it_shows_work_going_on_without_an_amount
    render_progress(label: "Preparing your export", show_value: true)
    assert_selector "[role='progressbar'][data-state='indeterminate'][aria-busy='true']"
    assert_no_selector "[aria-valuenow]"
    assert_no_selector "[aria-valuetext]"
    assert_no_selector "[data-ui--progress-value-value]"
    assert_selector "[data-slot='progress-indicator'].animate-\\[velvetkit-progress_1\\.4s_ease-in-out_infinite\\]"
    assert_no_selector "[data-slot='progress-indicator'][style]"
    assert_selector "[data-ui--progress-target='text'].hidden"
  end

  def test_the_label_names_the_bar
    render_progress(value: 10, label: "Uploading report.pdf")
    id = page.find("span", text: "Uploading report.pdf")["id"]
    assert_selector "[role='progressbar'][aria-labelledby='#{id}']"
    assert_no_selector "[role='progressbar'][aria-label]"
  end

  def test_without_a_label_it_has_a_default_name_that_can_be_replaced
    render_progress(value: 10)
    assert_selector "[role='progressbar'][aria-label='Progress']"
    assert_no_selector "[data-slot='progress'] > div.flex"
    render_progress(value: 10, aria: { label: "Storage used" })
    assert_selector "[role='progressbar'][aria-label='Storage used']"
  end

  def test_value_is_shown_only_when_asked
    render_progress(value: 40, label: "Profile")
    assert_selector "[data-ui--progress-target='text'].hidden"
    render_progress(value: 40, label: "Profile", show_value: true)
    assert_selector "[data-ui--progress-target='text']:not(.hidden)", text: "40%"
  end

  def test_sizes_and_tones
    render_progress(value: 5, size: :lg, tone: :warning)
    assert_selector "[role='progressbar'].h-3.bg-amber-500\\/15"
    assert_selector "[data-slot='progress-indicator'].bg-amber-500"
    render_progress(value: 5, size: :nonsense, tone: :nonsense)
    assert_selector "[role='progressbar'].h-2.bg-primary\\/15"
  end

  def test_gives_the_controller_what_it_needs_to_move_the_bar
    render_progress(value: 2.5, max: 10)
    assert_selector "[data-ui--progress-value-value='2.5'][data-ui--progress-max-value='10']"
    assert_selector "[data-ui--progress-determinate-class][data-ui--progress-indeterminate-class]"
    assert_selector "[role='progressbar'][data-ui--progress-target='bar'] [data-ui--progress-target='indicator']"
  end

  def render_storage(**opts)
    render_inline(UI::Progress.new(max: 15, label: "Storage", value_text: "%{value} GB of %{max} GB",
                                   segment_text: "%{value} GB", show_value: true, **opts)) do |progress|
      progress.with_segment(value: 6.4, label: "Photos")
      progress.with_segment(value: 3.1, label: "Mail")
      progress.with_segment(value: 2, label: "Documents", color: 5)
    end
  end

  def test_segments_add_up_to_the_bars_value
    render_storage
    assert_selector "[role='progressbar'][aria-valuenow='11.5'][aria-valuetext='11.5 GB of 15 GB']"
    assert_selector "[data-ui--progress-target='text']", text: "11.5 GB of 15 GB"
    assert_selector "[data-slot='progress-indicator'][style='width: 76%']"
    assert_selector "[data-ui--progress-value-value='11.5']"
  end

  def test_each_segment_is_sized_by_its_share_and_coloured_in_turn
    render_storage
    segments = page.all("[data-slot='progress-indicator'] > [data-slot='progress-segment']")
    assert_equal [ "flex: 6.4 1 0%", "flex: 3.1 1 0%", "flex: 2 1 0%" ], segments.map { |s| s["style"] }
    assert_equal %w[bg-chart-1 bg-chart-2 bg-chart-5], segments.map { |s| s["class"][/bg-chart-\d/] }
    assert_equal "Photos: 6.4 GB", segments.first["title"]
    assert_selector "[data-slot='progress-indicator'].flex:not(.bg-primary)"
  end

  def test_a_legend_names_each_segment_with_its_amount
    render_storage
    items = page.all("[data-slot='progress-legend'] li").map { |li| li.text.squish }
    assert_equal [ "Photos 6.4 GB", "Mail 3.1 GB", "Documents 2 GB" ], items
    assert_selector "[data-slot='progress-legend'] li span.bg-chart-5.rounded-full", count: 1
  end

  def test_the_legend_can_be_left_out_and_the_amounts_written_per_segment
    render_inline(UI::Progress.new(max: 100, legend: false, segment_text: "%{percent}%")) do |progress|
      progress.with_segment(value: 30, label: "Done")
      progress.with_segment(value: 10, label: "In review", value_text: "10 tasks")
    end
    assert_no_selector "[data-slot='progress-legend']"
    assert_equal [ "Done: 30%", "In review: 10 tasks" ], page.all("[data-slot='progress-segment']").map { |s| s["title"] }
  end

  def test_segments_past_max_are_capped_at_a_full_bar
    render_inline(UI::Progress.new(max: 10)) do |progress|
      progress.with_segment(value: 8, label: "A")
      progress.with_segment(value: 7, label: "B")
      progress.with_segment(value: -3, label: "C")
    end
    assert_selector "[role='progressbar'][aria-valuenow='10'][data-state='complete']"
  end

  def test_segments_with_no_max_fill_the_bar_as_shares_of_a_whole
    render_inline(UI::Progress.new(label: "Visits by source")) do |progress|
      progress.with_segment(value: 5_210, label: "Search")
      progress.with_segment(value: 2_870, label: "Direct")
      progress.with_segment(value: 1_420, label: "Social")
    end
    assert_selector "[role='progressbar'][aria-valuenow='9500'][aria-valuemax='9500'][data-state='complete']"
    assert_selector "[data-slot='progress-indicator'][style='width: 100%']"
    assert_selector "[data-ui--progress-max-value='9500']"
    assert_no_selector "[aria-busy]"
    items = page.all("[data-slot='progress-legend'] li").map { |li| li.text.squish }
    assert_equal [ "Search 55%", "Direct 30%", "Social 15%" ], items
  end

  def test_shares_of_a_whole_can_still_show_their_values
    render_inline(UI::Progress.new(segment_text: "%{value} visits")) do |progress|
      progress.with_segment(value: 30, label: "Search")
      progress.with_segment(value: 10, label: "Direct")
    end
    assert_equal [ "Search 30 visits", "Direct 10 visits" ],
                 page.all("[data-slot='progress-legend'] li").map { |li| li.text.squish }
  end

  def test_segments_that_add_up_to_nothing_leave_the_bar_empty
    render_inline(UI::Progress.new(label: "Nothing yet")) do |progress|
      progress.with_segment(value: 0, label: "Search")
    end
    assert_selector "[role='progressbar'][aria-valuenow='0'][aria-valuemax='100'][data-state='loading']"
    assert_selector "[data-slot='progress-indicator'][style='width: 0%']"
  end

  def test_a_single_bar_has_no_segments_or_legend
    render_progress(value: 40, label: "Upload")
    assert_no_selector "[data-slot='progress-segment']"
    assert_no_selector "[data-slot='progress-legend']"
    assert_selector "[data-slot='progress-indicator'].bg-primary"
  end

  def test_passes_class_and_attributes_through
    render_progress(value: 1, id: "upload", class: "max-w-sm", data: { turbo_permanent: true })
    assert_selector "#upload.w-full.max-w-sm[data-turbo-permanent][data-controller='ui--progress']"
  end

  def test_a_decimal_max_is_written_plainly
    render_inline(UI::Progress.new(value: 1, max: BigDecimal("2.5")))
    assert_selector "[role='progressbar'][aria-valuemax='2.5'][aria-valuenow='1']"
  end

  TOO_LARGE = [ BigDecimal("1e31"), BigDecimal("1e309"), 10**31, 10**309, 1e31, Float::INFINITY, BigDecimal("Infinity") ].freeze

  def test_a_max_too_large_to_show_leaves_the_bar_without_an_amount
    TOO_LARGE.each do |max|
      [ 1, max ].each do |value|
        render_progress(value: value, max: max, label: "Importing", show_value: true)
        assert_selector "[role='progressbar'][data-state='indeterminate'][aria-busy='true']:not([aria-valuenow])"
        assert_selector "[data-slot='progress']:not([data-ui--progress-value-value])"
        assert_selector "[data-ui--progress-target='text'].hidden"
      end
    end
  end

  def test_a_max_too_large_to_show_keeps_the_legends_amounts
    render_storage(max: 10**31)
    assert_selector "[role='progressbar'][data-state='indeterminate']"
    assert_equal [ "Photos 6.4 GB", "Mail 3.1 GB", "Documents 2 GB" ], legend_items
    render_storage(max: 10**31, segment_text: "%{percent}%")
    assert_equal [ "Photos —", "Mail —", "Documents —" ], legend_items
  end

  def test_a_max_that_is_zero_or_not_a_number_is_the_default
    [ Float::NAN, BigDecimal("NaN"), -Float::INFINITY, 0, BigDecimal("1e-32") ].each do |max|
      render_progress(value: 40, max: max)
      assert_selector "[role='progressbar'][aria-valuenow='40'][aria-valuemax='100']"
    end
  end

  def test_a_value_too_large_to_show_fills_the_bar
    TOO_LARGE.each do |value|
      render_progress(value: value, max: 12)
      assert_selector "[role='progressbar'][aria-valuenow='12'][aria-valuemax='12'][data-state='complete']"
    end
    render_progress(value: -Float::INFINITY)
    assert_selector "[role='progressbar'][aria-valuenow='0']"
  end

  def test_a_value_that_is_not_a_number_is_no_amount
    [ Float::NAN, BigDecimal("NaN") ].each do |value|
      render_progress(value: value)
      assert_selector "[role='progressbar'][data-state='indeterminate']:not([aria-valuenow])"
    end
  end

  def test_a_segment_too_large_to_show_adds_nothing
    [ *TOO_LARGE, Float::NAN, BigDecimal("NaN") ].each do |value|
      [ [ nil, "40", [ "A —", "B 75%", "C 25%" ] ], [ 80, "40", [ "A —", "B 30", "C 10" ] ] ].each do |max, now, items|
        render_inline(UI::Progress.new(max: max)) do |progress|
          progress.with_segment(value: value, label: "A")
          progress.with_segment(value: 30, label: "B")
          progress.with_segment(value: 10, label: "C")
        end
        assert_equal now, page.find("[role='progressbar']")["aria-valuenow"]
        assert_equal items, legend_items
        assert_equal "flex: 0 1 0%", page.first("[data-slot='progress-segment']")["style"]
      end
    end
  end

  def test_a_decimal_is_written_with_up_to_30_decimals
    render_progress(value: BigDecimal("0.#{'1' * 31}"), max: BigDecimal("2.#{'1' * 31}"))
    bar = page.find("[role='progressbar']")
    assert_equal [ "0.#{'1' * 30}", "2.#{'1' * 30}" ], [ bar["aria-valuenow"], bar["aria-valuemax"] ]
  end

  def legend_items = page.all("[data-slot='progress-legend'] li").map { |li| li.text.squish }
end
