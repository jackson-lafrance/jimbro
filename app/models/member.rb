class Member < ApplicationRecord
  has_secure_password

  has_many :session_attendances

  has_many :sessions, through: :session_attendances

  validates :email, uniqueness: { case_sensitive: false }, presence: true
  validates :name, presence: true
  validates :dob, presence: true
end
