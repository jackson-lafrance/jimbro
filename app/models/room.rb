class Room < ApplicationRecord
  has_many :room_bookings

  has_many :sessions, through: :room_bookings

  validates :name, uniqueness: { case_sensitive: false }, presence: true
  validates :capacity, numericality: { greater_than: 0 }
end
