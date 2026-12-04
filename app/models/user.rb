require "uri"

class User < ApplicationRecord
  has_many :posts, dependent: :destroy
  has_many :attachments, through: :posts
  has_one  :address, dependent: :destroy
  has_one_attached :profile_picture

  has_secure_password

  before_validation :normalize_fields
  after_destroy :record_deletion

  validates :name, presence: true,
                   length: { maximum: 50 }

  validates :username, presence: true,
                       length: { minimum: 3, maximum: 50 },
                       uniqueness: true

  validates :email, presence: true,
                    uniqueness: true,
                    length: { maximum: 100 },
                    format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :password, length: { minimum: 6 },
                       allow_nil: true

  validates :role, inclusion: { in: %w[user admin] }

  validate :valid_profile_picture

  scope :search, lambda { |term|
    term = term.to_s.strip
    next all if term.empty?

    pattern = "%#{sanitize_sql_like(term.downcase)}%"
    matches = where('users.username LIKE :p OR users.email LIKE :p', p: pattern)
    term.match?(/\A\d+\z/) ? matches.or(where(id: term.to_i)) : matches
  }

  SORTABLE_COLUMNS = %w[name created_at updated_at].freeze

  # Whitelisted ordering so user input never reaches the SQL ORDER BY.
  def self.sorted(column, direction)
    return order(:id) unless SORTABLE_COLUMNS.include?(column)

    direction = direction == 'desc' ? :desc : :asc
    return order(arel_table[:name].lower.public_send(direction)) if column == 'name'

    order(column => direction)
  end

  def admin?
    role == "admin"
  end

  private

  def normalize_fields
    self.email = email.strip.downcase if email
    self.username = username.strip.downcase if username
  end

  def record_deletion
    DeletedAccount.create!
  end

  def valid_profile_picture
    return unless profile_picture.attached?

    allowed_types = ["image/jpeg", "image/png", "image/webp"]

    unless allowed_types.include?(profile_picture.content_type)
      errors.add(:profile_picture, "must be a JPG, PNG or WebP image")
    end

    if profile_picture.byte_size > 5.megabytes
      errors.add(:profile_picture, "must be smaller than 5 MB")
    end
  end
end