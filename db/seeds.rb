# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Seeding database..."

# Create users
users = [
  { name: "John Doe", email: "john@example.com" },
  { name: "Jane Smith", email: "jane@example.com" },
  { name: "Bob Wilson", email: "bob@example.com" }
]

users.each do |user_attrs|
  user = User.find_or_create_by!(email: user_attrs[:email]) do |u|
    u.name = user_attrs[:name]
  end
  puts "Created user: #{user.name} (#{user.email})"
end

# Create teams
teams = [
  { name: "Development Team", description: "Software development team" },
  { name: "Marketing Team", description: "Marketing and sales team" },
  { name: "Finance Team", description: "Financial operations team" }
]

teams.each do |team_attrs|
  team = Team.find_or_create_by!(name: team_attrs[:name]) do |t|
    t.description = team_attrs[:description]
  end
  puts "Created team: #{team.name}"
end

# Create stocks
stocks = [
  { symbol: "AAPL", name: "Apple Inc." },
  { symbol: "GOOGL", name: "Alphabet Inc." },
  { symbol: "MSFT", name: "Microsoft Corporation" },
  { symbol: "TSLA", name: "Tesla, Inc." },
  { symbol: "AMZN", name: "Amazon.com, Inc." }
]

stocks.each do |stock_attrs|
  stock = Stock.find_or_create_by!(symbol: stock_attrs[:symbol]) do |s|
    s.name = stock_attrs[:name]
  end
  puts "Created stock: #{stock.symbol} - #{stock.name}"
end

# Create some sample transactions
puts "\nCreating sample transactions..."

# Get some wallets
user_wallet = User.first.wallet
team_wallet = Team.first.wallet
stock_wallet = Stock.first.wallet

# Add some initial credits
Credit.create_transaction(
  target_wallet: user_wallet,
  amount: 1000.00,
  description: "Initial deposit for user"
)

Credit.create_transaction(
  target_wallet: team_wallet,
  amount: 5000.00,
  description: "Initial budget for team"
)

Credit.create_transaction(
  target_wallet: stock_wallet,
  amount: 2500.00,
  description: "Stock investment fund"
)

# Create some transfers
Transfer.create_transaction(
  source_wallet: team_wallet,
  target_wallet: user_wallet,
  amount: 500.00,
  description: "Bonus payment to user"
)

Transfer.create_transaction(
  source_wallet: user_wallet,
  target_wallet: stock_wallet,
  amount: 200.00,
  description: "Investment in stocks"
)

# Create a debit
Debit.create_transaction(
  source_wallet: team_wallet,
  amount: 300.00,
  description: "Office expenses"
)

puts "\nSample data created successfully!"
puts "Users: #{User.count}"
puts "Teams: #{Team.count}"
puts "Stocks: #{Stock.count}"
puts "Wallets: #{Wallet.count}"
puts "Transactions: #{Transaction.count}"
