require "test_helper"

class UserTest < ActiveSupport::TestCase
  def build_user(**attrs)
    User.new({ name: "Test", username: "tester", email: "tester@email.com",
               password: "secret1", password_confirmation: "secret1" }.merge(attrs))
  end

  test "valid user" do
    assert build_user.valid?
  end

  test "username must be at least 3 characters" do
    assert_not build_user(username: "ab").valid?
  end

  test "email must be valid and unique" do
    assert_not build_user(email: "not-an-email").valid?
    assert_not build_user(email: users(:john).email.upcase).valid?
  end

  test "password must be at least 6 characters" do
    assert_not build_user(password: "12345", password_confirmation: "12345").valid?
  end

  test "password is stored as a bcrypt digest" do
    user = build_user
    user.save!
    assert_not_equal "secret1", user.password_digest
    assert user.authenticate("secret1")
  end
end
