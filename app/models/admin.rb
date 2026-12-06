class Admin < ApplicationRecord
  has_secure_password

  has_many :sessions

  validates :email, presence: true, uniqueness: { case_sensitive: false },
    format: { with: URI::MailTo::EMAIL_REGEXP }
end
