class Debit < Transaction
  # Debit transactions represent money going out of a wallet to external destination
  # source_wallet should be present, target_wallet should be nil

  validate :sufficient_balance, on: :create

  def self.create_transaction(source_wallet:, amount:, description: nil)
    ApplicationRecord.transaction do
      debit = create!(
        source_wallet: source_wallet,
        amount: amount,
        description: description
      )
      source_wallet.refresh_balance!
      debit
    end
  end

  private

  def sufficient_balance
    if source_wallet && amount && source_wallet.balance < amount
      errors.add(:amount, 'insufficient balance in source wallet')
    end
  end
end
