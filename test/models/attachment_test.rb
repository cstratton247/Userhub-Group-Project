require "test_helper"

class AttachmentTest < ActiveSupport::TestCase
  def attachment_for(post, **attrs)
    Attachment.new({ post: post, file_name: "a.pdf", file_type: "application/pdf", file_size: 10 }.merge(attrs))
  end

  test "name, type and a positive size are required" do
    attachment = attachment_for(posts(:oop), file_name: "", file_type: "", file_size: 0)
    assert_not attachment.valid?
    assert attachment.errors[:file_name].any?
    assert attachment.errors[:file_type].any?
    assert attachment.errors[:file_size].any?
  end

  test "a post can have at most five attachments" do
    post = posts(:oop)
    5.times { |i| attachment_for(post, file_name: "f#{i}.pdf").save! }
    sixth = attachment_for(post, file_name: "f6.pdf")
    assert_not sixth.valid?
    assert_match "at most 5", sixth.errors.full_messages.join
  end
end
