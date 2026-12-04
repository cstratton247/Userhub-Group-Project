class Post < ApplicationRecord
  SORTABLE_COLUMNS = %w[title created_at updated_at].freeze

  belongs_to :user
  has_many :attachments, dependent: :destroy

  validates :title,   presence: true, length: { maximum: 100 }
  validates :content, presence: true, length: { maximum: 5000 }

  scope :recent, ->(count = 5) { order(created_at: :desc).limit(count) }
  scope :title_like, lambda { |term|
    term.present? ? where('posts.title LIKE ?', "%#{sanitize_sql_like(term.strip)}%") : all
  }
  scope :attachment_named, lambda { |term|
    next all if term.blank?

    matching = Attachment.where('attachments.file_name LIKE ?', "%#{sanitize_sql_like(term.strip)}%")
    where(id: matching.select(:post_id))
  }
  scope :with_attachments,    -> { where(id: Attachment.select(:post_id)) }
  scope :without_attachments, -> { where.not(id: Attachment.select(:post_id)) }

  # Whitelisted ordering so user input never reaches the SQL ORDER BY.
  def self.sorted(column, direction)
    column = SORTABLE_COLUMNS.include?(column) ? column : 'created_at'
    order(column => (direction == 'asc' ? :asc : :desc))
  end
end
