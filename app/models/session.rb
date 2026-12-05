class Session < ApplicationRecord
  belongs_to :admin
  belongs_to :trainer

  has_one :room_booking
  has_one :room, through: :room_booking

  has_many :session_attendances
  has_many :members, through: :session_attendances

  validates :capacity, numericality: { greater_than: 0 }
  validates :name, presence: true
  validates :genre, presence: true

  validate :genre_must_be_valid
  validate :capacity_must_be_less_than_or_equal_to_room_capacity

  def genre_must_be_valid
    errors.add(:genre, "Genre must be in `personal` or `group`") unless !genre || genre == "personal" || genre == "group"
  end

  def capacity_must_be_less_than_or_equal_to_room_capacity
    errors.add(:capacity, "Capacity must be less than or equal to room capacity") unless !capacity || capacity <= room.capacity
  end
end
