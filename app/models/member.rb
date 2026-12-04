class Member < ApplicationRecord
  has_secure_password

  validates :email, uniqueness: { case_sensitive: false }, presence: true
  validates :name, presence: true
  validates :dob, presence: true
end
