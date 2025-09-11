class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions do |t|
      t.string :type, null: false
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.references :source_wallet, null: true, foreign_key: { to_table: :wallets }
      t.references :target_wallet, null: true, foreign_key: { to_table: :wallets }
      t.text :description

      t.timestamps
    end

    add_index :transactions, :type
    add_index :transactions, :created_at
  end
end
