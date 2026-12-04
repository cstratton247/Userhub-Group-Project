require "test_helper"

class ReportsControllerTest < ActionDispatch::IntegrationTest
  test "reports require login" do
    get master_report_path
    assert_redirected_to login_path
  end

  test "regular users cannot see reports" do
    log_in_as users(:john)
    get master_report_path
    assert_redirected_to root_path
  end

  test "admin sees the master report with post counts" do
    log_in_as users(:admin)
    get master_report_path
    assert_response :success
    assert_select "h2", "Master Report"
    assert_match "john_smith", response.body
    assert_match "123 Main St, Ohio", response.body
  end

  test "master report exports as CSV" do
    log_in_as users(:admin)
    get master_report_path(format: :csv)
    assert_response :success
    assert_equal "text/csv", response.media_type
    assert_match "User ID,Username,Email,Address,Number of Posts", response.body
    assert_match "john_smith,john@email.com,\"123 Main St, Ohio\",2", response.body
  end

  test "user detail report lists the user's posts" do
    log_in_as users(:admin)
    get user_detail_report_path(user_id: users(:john).id)
    assert_response :success
    assert_match "My First Ruby Project", response.body
    assert_match "Number of Posts:", response.body
  end

  test "user detail report with an unknown user redirects" do
    log_in_as users(:admin)
    get user_detail_report_path(user_id: 0)
    assert_redirected_to admin_reports_path
  end

  test "post report totals attachments" do
    log_in_as users(:admin)
    get post_report_path(format: :csv, user_id: users(:john).id)
    assert_response :success
    assert_match "project.zip", response.body
    assert_match "class_diagram.png", response.body
    assert_match "Total Number of Attachments,2", response.body
  end

  test "CSV export neutralises spreadsheet formulas" do
    users(:john).posts.create!(title: "=HYPERLINK(\"http://evil\")", content: "x")
    log_in_as users(:admin)
    get post_report_path(format: :csv)
    assert_match "'=HYPERLINK", response.body
  end
end
