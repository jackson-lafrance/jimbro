class RoomBooking < ApplicationRecord
  belongs_to :room
  belongs_to :session

  validates :starts_at, presence: true
  validates :ends_at, presence: true

  validate :starts_at_cannot_be_greater_than_ends_at

  def starts_at_cannot_be_greater_than_ends_at
    errors.add(:starts_at, "ends at can't be less than starts at") unless !starts_at || !ends_at || starts_at < ends_at
  end
end
