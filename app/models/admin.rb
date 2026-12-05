class Admin < ApplicationRecord
  has_secure_password

  has_many :sessions

  validates :email, uniqueness: { case_sensitive: false }
end
