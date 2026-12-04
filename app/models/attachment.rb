class Attachment < ApplicationRecord
  MAX_PER_POST = 5

  belongs_to :post

  validates :file_name, presence: true, length: { maximum: 255 }
  validates :file_type, presence: true
  validates :file_size, numericality: { only_integer: true, greater_than: 0 }
  validate :post_has_room, on: :create

  private

  def post_has_room
    return if post.nil?

    if post.attachments.count >= MAX_PER_POST
      errors.add(:base, "A post can have at most #{MAX_PER_POST} attachments")
    end
  end
end
