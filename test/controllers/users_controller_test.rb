require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "should get registration page" do
    get new_user_path
    assert_response :success
  end

  test "registering creates a user and logs them in" do
    assert_difference "User.count", 1 do
      post users_path, params: { user: { name: "Mike", username: "mike2026", email: "mike@email.com",
                                         password: "secret1", password_confirmation: "secret1" } }
    end
    assert_redirected_to user_path(User.find_by(email: "mike@email.com"))
  end

  test "invalid registration re-renders the form with errors" do
    assert_no_difference "User.count" do
      post users_path, params: { user: { name: "", username: "ab", email: "bad", password: "123" } }
    end
    assert_response :unprocessable_entity
    assert_select "div.error-box"
  end

  test "role cannot be set through the registration form" do
    post users_path, params: { user: { name: "Sneaky", username: "sneaky", email: "sneaky@email.com",
                                       password: "secret1", password_confirmation: "secret1", role: "admin" } }
    assert_equal "user", User.find_by(email: "sneaky@email.com").role
  end

  test "user list requires an administrator" do
    log_in_as users(:john)
    get users_path
    assert_redirected_to root_path
  end

  test "users cannot view another user's profile" do
    log_in_as users(:john)
    get user_path(users(:sara))
    assert_redirected_to root_path
  end

  test "deleting an account records it for the dashboard" do
    log_in_as users(:sara)
    assert_difference ["User.count", "Post.count"], -1 do
      assert_difference "DeletedAccount.count", 1 do
        delete user_path(users(:sara))
      end
    end
  end
end
