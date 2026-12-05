class AvailabilityWindow < ApplicationRecord
  belongs_to :trainer

  validates :starts_at, presence: true
  validates :ends_at, presence: true

  validate :starts_at_cannot_be_greater_than_ends_at
  validate :window_cannot_overlap_with_other_windows

  def starts_at_cannot_be_greater_than_ends_at
    errors.add(:starts_at, "ends at can't be less than starts at") unless !starts_at || !ends_at ||  starts_at < ends_at
  end

  def window_cannot_overlap_with_other_windows
    return if trainer.nil? || starts_at.nil? || ends_at.nil?
    others = trainer.availabilityWindows.where.not(id: id)
    others.each do |win| # get it do win instead of window
      errors.add(:starts_at, "can't overlap with another window") if starts_at < win.ends_at and win.starts_at < ends_at
    end
  end

  def save_with_trainer_lock!
    raise ArgumentError, "Only new availability windows can be saved with this method" unless new_record?

    trainer.with_lock do
      save!
    end
  end
end
