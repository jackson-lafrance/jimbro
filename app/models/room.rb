class Room < ApplicationRecord
  has_many :sessions

  validates :name, uniqueness: { case_sensitive: false }, presence: true
  validates :capacity, numericality: { greater_than: 0 }
end
