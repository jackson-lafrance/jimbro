class Admin < ApplicationRecord
  has_many :sessions

  validates :email, uniqueness: { case_sensitive: false }
end
