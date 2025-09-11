class Credit < Transaction
  # Credit transactions represent money coming into a wallet from external source
  # source_wallet should be nil, target_wallet should be present

  def self.create_transaction(target_wallet:, amount:, description: nil)
    ApplicationRecord.transaction do
      credit = create!(
        target_wallet: target_wallet,
        amount: amount,
        description: description
      )
      target_wallet.refresh_balance!
      credit
    end
  end
end
