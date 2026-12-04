class Address < ApplicationRecord
  belongs_to :user

  before_validation { [street, city, state].each { |v| v&.strip! } }

  validates :street, presence: true, length: { maximum: 100 }
  validates :city,   presence: true, length: { maximum: 60 }
  validates :state,  presence: true, length: { maximum: 40 }
  validates :user_id, uniqueness: { message: 'already has an address' }

  def to_s
    "#{street}, #{city}, #{state}"
  end
end
