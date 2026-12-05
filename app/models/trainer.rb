class Trainer < ApplicationRecord
  has_secure_password

  has_many :availabilityWindows
  has_many :sessions

  validates :email, uniqueness: { case_sensitive: false }, presence: true
  validates :name, presence: true
end
