class Session < ApplicationRecord
  belongs_to :admin
  belongs_to :trainer

  has_many :room_bookings
  has_many :session_attendances

  has_many :members, through: :session_attendances
  has_one :room, through: :room_bookings

  validates :capacity, numericality: { greater_than: 0 }
  validates :name, presence: true
  validates :genre, presence: true
  validate :genre_must_be_valid

  def genre_must_be_valid
    errors.add(:genre, "Genre must be in `personal` or `group`") unless genre == "personal" || genre == "group"
  end
end
