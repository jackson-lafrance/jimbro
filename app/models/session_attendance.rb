class SessionAttendance < ApplicationRecord
  belongs_to :session
  belongs_to :member

  validate :session_must_be_in_the_future
  validate :session_must_not_be_full
  validate :session_must_not_overlap

  def save_with_session_lock
    raise ArgumentError, "Only new attendances can be saved with this method" unless new_record?

    if session.nil? || member.nil?
      valid?
      raise ActiveRecord::RecordInvalid.new(self)
    end

    session.with_lock do
      member.with_lock do
        save!
      end
    end
  end

  def cancel!
    booked_session = session

    booked_session.with_lock do
      if booked_session.genre == "personal"
        booked_session.destroy!
      else
        destroy!
      end
    end
  end

  private

  def session_must_not_be_full
    return if session.nil?

    errors.add(:session, "can't join a session thats full") unless session.members.count < session.capacity
  end

  def session_must_not_overlap
    return if member.nil? || session.nil?

    member.session_attendances.each do |att|
      if att.session.starts_at < session.ends_at && session.starts_at < att.session.ends_at
        errors.add(:session, "members cant attend overlapping sessions")
      end
    end
  end

  def session_must_be_in_the_future
    return if session.nil?

    errors.add(:session, "members cant attend a session in the past") if session.starts_at < Time.current
  end
end
