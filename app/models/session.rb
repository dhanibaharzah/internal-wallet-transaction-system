class Session < ApplicationRecord
  belongs_to :user

  validates :token, presence: true, uniqueness: true
  validates :expires_at, presence: true

  before_validation :generate_token, on: :create

  scope :active, -> { where('expires_at > ?', Time.current) }
  scope :expired, -> { where('expires_at <= ?', Time.current) }

  def expired?
    expires_at <= Time.current
  end

  def self.create_for_user(user, duration: 24.hours)
    create!(
      user: user,
      expires_at: Time.current + duration
    )
  end

  def self.cleanup_expired
    expired.delete_all
  end

  private

  def generate_token
    self.token = SecureRandom.hex(32) if token.blank?
  end
end
