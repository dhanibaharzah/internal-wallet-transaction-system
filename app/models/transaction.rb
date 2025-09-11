class Transaction < ApplicationRecord
  belongs_to :source_wallet, class_name: 'Wallet', optional: true
  belongs_to :target_wallet, class_name: 'Wallet', optional: true

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :type, presence: true

  # Custom validation for wallet requirements based on transaction type
  validate :validate_wallet_requirements

  # Ensure database transactions for ACID compliance
  after_create :update_wallet_balances
  after_destroy :update_wallet_balances

  private

  def validate_wallet_requirements
    case type
    when 'Credit'
      errors.add(:source_wallet, 'must be nil for credit transactions') if source_wallet.present?
      errors.add(:target_wallet, 'must be present for credit transactions') if target_wallet.blank?
    when 'Debit'
      errors.add(:target_wallet, 'must be nil for debit transactions') if target_wallet.present?
      errors.add(:source_wallet, 'must be present for debit transactions') if source_wallet.blank?
    when 'Transfer'
      errors.add(:source_wallet, 'must be present for transfer transactions') if source_wallet.blank?
      errors.add(:target_wallet, 'must be present for transfer transactions') if target_wallet.blank?
      errors.add(:source_wallet, 'cannot be the same as target wallet') if source_wallet == target_wallet
    end
  end

  def update_wallet_balances
    ApplicationRecord.transaction do
      source_wallet&.refresh_balance!
      target_wallet&.refresh_balance!
    end
  end
end
