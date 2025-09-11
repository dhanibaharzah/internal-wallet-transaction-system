class Transfer < Transaction
  # Transfer transactions represent money moving between two wallets
  # Both source_wallet and target_wallet should be present

  validate :sufficient_balance, on: :create

  def self.create_transaction(source_wallet:, target_wallet:, amount:, description: nil)
    ApplicationRecord.transaction do
      transfer = create!(
        source_wallet: source_wallet,
        target_wallet: target_wallet,
        amount: amount,
        description: description
      )
      source_wallet.refresh_balance!
      target_wallet.refresh_balance!
      transfer
    end
  end

  private

  def sufficient_balance
    if source_wallet && amount && source_wallet.balance < amount
      errors.add(:amount, 'insufficient balance in source wallet')
    end
  end
end
