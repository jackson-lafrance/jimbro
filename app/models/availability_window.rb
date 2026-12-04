class AvailabilityWindow < ApplicationRecord
  belongs_to :trainer

  validate :starts_at_cannot_be_greater_than_ends_at

  def starts_at_cannot_be_greater_than_ends_at
    errors.add(:starts_at, "can't be greater than ends at") if starts_at > ends_at
  end
end
