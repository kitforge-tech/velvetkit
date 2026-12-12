require "test_helper"

class TableDemoTest < ActionDispatch::IntegrationTest
  test "saves what it can take" do
    patch demo_table_path, params: { lines: { "1" => { quantity: "3", note: "Urgent" } } }
    assert_response :no_content
  end

  test "names the field it can't" do
    patch demo_table_path, params: { lines: { "1" => { quantity: "3" }, "2" => { quantity: "500" } } }
    assert_response :unprocessable_entity
    assert_equal({ "lines[2][quantity]" => "Only 100 in stock" }, response.parsed_body["errors"])
  end

  test "takes a row's new place" do
    patch demo_positions_path, params: { id: "2", position: "1", ids: %w[2 1] }
    assert_response :no_content
  end
end
