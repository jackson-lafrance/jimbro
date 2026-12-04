class Trainer < ApplicationRecord
  has_many :availabilityWindows
  has_many :sessions

  has_many :room_bookings
  has_many :sessions, through: :room_bookings

  validates :email, uniqueness: { case_sensitive: false }, presence: true
  validates :name, presence: true
end
