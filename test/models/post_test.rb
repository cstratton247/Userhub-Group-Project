require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "title and content are required" do
    post = Post.new(user: users(:john))
    assert_not post.valid?
    assert_includes post.errors[:title], "can't be blank"
    assert_includes post.errors[:content], "can't be blank"
  end
end
