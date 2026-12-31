require "test_helper"

# A preview's number param stays within the range its control offers.
class PreviewParamsTest < ActionDispatch::IntegrationTest
  test "the carousel preview shows from 1 to 12 items" do
    { 8 => 8, 1 => 1, 12 => 12, 0 => 1, -3 => 1, 13 => 12, 40 => 12, "" => 8 }.each do |count, shown|
      get "/lookbook/preview/ui/carousel/playground", params: { count: count }
      assert_response :success
      assert_select "[data-controller='ui--carousel'] li", { count: shown }, "count=#{count}"
    end
  end

  test "the one-time code preview shows from 1 to 8 boxes" do
    { 6 => 6, 1 => 1, 8 => 8, 0 => 1, -3 => 1, 9 => 8, 40 => 8, "" => 6 }.each do |length, shown|
      get "/lookbook/preview/ui/otp_input/playground", params: { length: length }
      assert_response :success
      assert_select "[data-slot='otp-slot']", { count: shown }, "length=#{length}"
      assert_select "input[name=code][maxlength='#{shown}']"
    end
  end

  test "the one-time code preview splits its longest code into two groups" do
    get "/lookbook/preview/ui/otp_input/playground", params: { length: 40, grouped: true }
    assert_response :success
    assert_select "[data-slot='otp-slot']", count: 8
    assert_select "[data-slot='otp-separator']", count: 1
  end

  test "the money preview reads up to 30 digits, with up to 6 decimals" do
    { "123456.5" => "123456.50", "9" * 30 => "#{'9' * 30}.00", "9" * 40 => "#{'9' * 30}.00", "1e31" => nil, "" => nil }.each do |value, posted|
      get "/lookbook/preview/ui/money_input/playground", params: { value: value }
      assert_response :success
      assert_equal posted.to_s, css_select("input[type=hidden][name=amount]").first["value"].to_s, "value=#{value}"
    end
    { 0 => 0, 2 => 2, 6 => 6, 7 => 6, 40 => 6, -3 => 0, "" => 2 }.each do |precision, used|
      get "/lookbook/preview/ui/money_input/playground", params: { precision: precision }
      assert_response :success
      assert_select "[data-ui--money-input-precision-value='#{used}']", { count: 1 }, "precision=#{precision}"
    end
  end

  test "the chart preview writes up to 4 decimals" do
    %w[currency percent].each do |format|
      { 0 => 0, 2 => 2, 4 => 4, 5 => 4, 40 => 4, -3 => 0 }.each do |precision, used|
        get "/lookbook/preview/ui/chart/playground", params: { format: format, precision: precision }
        assert_response :success
        cell = css_select("table td").first.text
        assert_equal used, cell[/\.(\d+)/, 1].to_s.length, "#{format} precision=#{precision}: #{cell}"
      end
      get "/lookbook/preview/ui/chart/playground", params: { format: format }
      default = css_select("table td").first.text
      get "/lookbook/preview/ui/chart/playground", params: { format: format, precision: "" }
      assert_equal default, css_select("table td").first.text
    end
  end

  test "the data grid preview has from 1 to 100 rows on a page" do
    { 15 => 15, 1 => 1, 100 => 100, 0 => 1, -3 => 1, 101 => 100, 4000 => 100, "" => 15 }.each do |size, used|
      get "/lookbook/preview/ui/data_grid/playground", params: { page_size: size }
      assert_response :success
      assert_select "[data-ui--data-grid-page-size-value='#{used}']", { count: 1 }, "page_size=#{size}"
    end
  end

  test "the kbd preview reads up to 60 characters of each step" do
    get "/lookbook/preview/ui/kbd/playground", params: { keys: "a" * 70, then_keys: "b" * 70 }
    assert_response :success
    assert_equal [ "a" * 60, "b" * 60 ], css_select("[data-slot=kbd] kbd").map { _1.text.strip }
  end

  test "each limited param's control declares its range" do
    { "carousel" => { count: [ 1, 12 ] }, "otp_input" => { length: [ 1, 8 ] }, "money_input" => { precision: [ 0, 6 ] },
      "chart" => { precision: [ 0, 4 ] }, "data_grid" => { page_size: [ 1, 100 ] } }.each do |component, params|
      get "/lookbook/inspect/ui/#{component}/playground"
      assert_response :success
      params.each { |name, (min, max)| assert_select "input[type=number][name='#{name}'][min='#{min}'][max='#{max}']", 1 }
    end
    get "/lookbook/inspect/ui/kbd/playground"
    %w[keys then_keys].each { |name| assert_select "[name='#{name}'][maxlength='60']", 1 }
    get "/lookbook/inspect/ui/money_input/playground"
    assert_select "[name=value][maxlength='30']", 1
  end
end
