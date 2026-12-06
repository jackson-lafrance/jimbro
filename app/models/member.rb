class Member < ApplicationRecord
  has_secure_password

  has_many :session_attendances

  has_many :sessions, through: :session_attendances

  validates :email, uniqueness: { case_sensitive: false }, presence: true,
    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :dob, presence: true
  validates :dob, comparison: { less_than_or_equal_to: -> { Date.current } }, allow_nil: true
  validates :height, :weight, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validate :phone_format

  private

  def phone_format
    return if phone.blank?

    valid_format = phone.match?(/\A\+?(?:[0-9]+|\([0-9]+\))(?:[ .-]?(?:[0-9]+|\([0-9]+\)))*\z/)
    return if valid_format && phone.count("0-9").between?(7, 15)

    errors.add(:phone, "must contain 7–15 digits with an optional leading + and valid separators")
  end
end
