class Session < ApplicationRecord
  belongs_to :admin
  belongs_to :trainer
  belongs_to :room

  has_many :session_attendances
  has_many :members, through: :session_attendances

  validates :capacity, numericality: { greater_than: 0 }
  validates :name, presence: true
  validates :genre, presence: true
  validates :starts_at, :ends_at, presence: true

  validate :genre_must_be_valid
  validate :capacity_must_be_less_than_or_equal_to_room_capacity
  validate :ends_at_must_be_after_starts_at

  def genre_must_be_valid
    errors.add(:genre, "Genre must be in `personal` or `group`") unless !genre || genre == "personal" || genre == "group"
  end

  def capacity_must_be_less_than_or_equal_to_room_capacity
    return if capacity.nil? || room.nil? || room.capacity.nil?

    errors.add(:capacity, "Capacity must be less than or equal to room capacity") if capacity > room.capacity
  end

  def ends_at_must_be_after_starts_at
    return if starts_at.nil? || ends_at.nil?

    errors.add(:ends_at, "must be after starts at") if ends_at <= starts_at
  end
end
