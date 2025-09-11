class Wallet < ApplicationRecord
  belongs_to :owner, polymorphic: true

  has_many :credit_transactions, class_name: 'Transaction', foreign_key: 'target_wallet_id', dependent: :destroy
  has_many :debit_transactions, class_name: 'Transaction', foreign_key: 'source_wallet_id', dependent: :destroy

  validates :balance, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Calculate balance from transactions
  def calculated_balance
    credits = credit_transactions.sum(:amount) || 0
    debits = debit_transactions.sum(:amount) || 0
    credits - debits
  end

  # Update balance based on transactions
  def refresh_balance!
    update!(balance: calculated_balance)
  end

  # Get all transactions (credits and debits)
  def transactions
    Transaction.where("source_wallet_id = ? OR target_wallet_id = ?", id, id)
             .order(created_at: :desc)
  end
end
