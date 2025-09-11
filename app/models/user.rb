class User < ApplicationRecord
  has_one :wallet, as: :owner, dependent: :destroy
  has_many :sessions, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  after_create :create_wallet

  def authenticate_by_email(email)
    User.find_by(email: email)
  end

  private

  def create_wallet
    Wallet.create!(owner: self, balance: 0.0)
  end
end
