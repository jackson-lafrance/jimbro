class AvailabilityWindow < ApplicationRecord
  belongs_to :trainer

  validates :starts_at, presence: true
  validates :ends_at, presence: true

  validate :starts_at_cannot_be_greater_than_ends_at
  validate :window_must_be_in_the_future
  validate :window_cannot_overlap_with_other_windows

  def save_with_trainer_lock!
    raise ArgumentError, "Only new availability windows can be saved with this method" unless new_record?

    if trainer.nil?
      valid?
      raise ActiveRecord::RecordInvalid.new(self)
    end

    trainer.with_lock do
      save!
    end
  end

  def try_delete_with_trainer_lock
    trainer.with_lock do
      if starts_at <= Time.current
        message = "Cant delete availability thats already started"
        errors.add(:base, message)
        raise ActiveRecord::RecordNotDestroyed.new(message, self)
      end

      trainer.sessions.each do |sesh|
        if starts_at < sesh.ends_at && sesh.starts_at < ends_at
          message = "Cant delete availability that contains a session"
          errors.add(:base, message)
          raise ActiveRecord::RecordNotDestroyed.new(message, self)
        end
      end

      destroy
    end
  end

  private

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

  def window_must_be_in_the_future
    return if starts_at.nil?

    errors.add(:starts_at, "availability cant be in the past") if starts_at < Time.current
  end
end
