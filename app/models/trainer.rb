class Trainer < ApplicationRecord
  has_secure_password

  has_many :availabilityWindows
  has_many :sessions

  validates :email, uniqueness: { case_sensitive: false }, presence: true,
    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
end
