class SessionAttendance < ApplicationRecord
  belongs_to :session
  belongs_to :member
end
