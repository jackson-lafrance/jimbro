class Session < ApplicationRecord
  belongs_to :admin, optional: true
  belongs_to :trainer
  belongs_to :room

  has_many :session_attendances, dependent: :destroy
  has_many :members, through: :session_attendances

  validates :capacity, numericality: { greater_than: 0 }
  validates :name, presence: true
  validates :genre, presence: true
  validates :admin, presence: true, if: -> { genre == "group" }
  validates :starts_at, :ends_at, presence: true

  validate :genre_must_be_valid
  validate :capacity_must_be_less_than_or_equal_to_room_capacity
  validate :ends_at_must_be_after_starts_at
  validate :session_must_be_in_the_future
  validate :trainer_must_be_available
  validate :session_cannot_overlap_with_other_sessions
  validate :personal_training_must_have_one_capacity

  def save_with_room_and_trainer_lock!
    raise ArgumentError, "Only new sessions can be saved with this method" unless new_record?

    if room.nil? || trainer.nil?
      valid?
      raise ActiveRecord::RecordInvalid.new(self)
    end

    room.with_lock do
      trainer.with_lock do
        save!
      end
    end
  end

  private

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

  def session_must_be_in_the_future
    return if starts_at.nil?

    errors.add(:starts_at, "session cant be in the past") if starts_at < Time.current
  end

  def session_cannot_overlap_with_other_sessions
    return if room.nil? || starts_at.nil? || ends_at.nil? || trainer.nil?
    others = room.sessions.where.not(id: id)
    others.each do |sesh|
      errors.add(:starts_at, "can't overlap with another session on a room") if starts_at < sesh.ends_at and sesh.starts_at < ends_at
    end

    others = trainer.sessions.where.not(id: id)
    others.each do |sesh|
      errors.add(:starts_at, "can't overlap with another session on a trainer") if starts_at < sesh.ends_at and sesh.starts_at < ends_at
    end
  end

  def trainer_must_be_available
    return if trainer.nil? || starts_at.nil? || ends_at.nil?

    windows = trainer.availabilityWindows
    windows.each do |win|
      return if win.starts_at <= starts_at && win.ends_at >= ends_at
    end

    errors.add(:starts_at, "trainer must be available")
  end

  def personal_training_must_have_one_capacity
    errors.add(:capacity, "cant create a personal training session with more than 1 capacity") if genre == "personal" && capacity != 1
  end
end
