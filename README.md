# Internal Wallet Transaction System

A Ruby on Rails API for managing internal wallet transactions between entities (Users, Teams, Stocks).

## Features

✅ **Generic Wallet System**: Polymorphic wallet architecture supporting any entity type
✅ **Transaction Types**: Credit, Debit, and Transfer transactions using STI pattern
✅ **ACID Compliance**: All operations wrapped in database transactions
✅ **Balance Calculation**: Real-time balance calculation from transaction history
✅ **Custom Authentication**: Session-based authentication without external gems
✅ **Stock Price Integration**: LatestStockPrice library for fetching real-time stock prices
✅ **Comprehensive Validations**: Proper validation rules for transaction types

## Architecture

### Models

- **Wallet**: Polymorphic model that belongs to any entity (User, Team, Stock)
- **Transaction**: Base class with STI for Credit, Debit, Transfer
- **User, Team, Stock**: Entities that automatically get wallets
- **Session**: Custom authentication sessions

### Transaction Rules

- **Credit**: Money coming into a wallet (source_wallet = nil, target_wallet present)
- **Debit**: Money going out of a wallet (source_wallet present, target_wallet = nil)
- **Transfer**: Money moving between wallets (both source and target present)

## Getting Started

### Prerequisites

- Ruby 3.x
- Rails 8.0
- SQLite3

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   bundle install
   ```

3. Set up the database:
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

4. Start the server:
   ```bash
   rails server
   ```

The API will be available at `http://localhost:3000`

### Environment Variables

For **real stock price functionality**, you need to set your RapidAPI key:

1. **Get API Key:**
   - Go to [RapidAPI Latest Stock Price](https://rapidapi.com/suneetk92/api/latest-stock-price)
   - Sign up/Login to RapidAPI
   - Subscribe to the API (free tier available)
   - Copy your API key

2. **Set Environment Variable:**
   ```bash
   export RAPIDAPI_KEY=your_actual_api_key_here
   rails server
   ```

**Note:** If no API key is set, the stock price endpoint will return mock data for testing purposes.

## API Documentation

### Authentication

All endpoints except `/api/auth/sign_in` require authentication via Bearer token.

#### Sign In
```http
POST /api/auth/sign_in
Content-Type: application/json

{
  "email": "john@example.com"
}
```

Response:
```json
{
  "message": "Signed in successfully",
  "token": "abc123...",
  "expires_at": "2024-01-01T12:00:00Z",
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com"
  }
}
```

#### Sign Out
```http
DELETE /api/auth/sign_out
Authorization: Bearer <token>
```

#### Get Profile
```http
GET /api/auth/profile
Authorization: Bearer <token>
```

### Users

#### List Users
```http
GET /api/users
Authorization: Bearer <token>
```

#### Create User
```http
POST /api/users
Authorization: Bearer <token>
Content-Type: application/json

{
  "user": {
    "name": "Alice Johnson",
    "email": "alice@example.com"
  }
}
```

#### Get User
```http
GET /api/users/:id
Authorization: Bearer <token>
```

### Teams

#### List Teams
```http
GET /api/teams
Authorization: Bearer <token>
```

#### Create Team
```http
POST /api/teams
Authorization: Bearer <token>
Content-Type: application/json

{
  "team": {
    "name": "Engineering Team",
    "description": "Software engineering team"
  }
}
```

### Stocks

#### List Stocks
```http
GET /api/stocks
Authorization: Bearer <token>
```

#### Create Stock
```http
POST /api/stocks
Authorization: Bearer <token>
Content-Type: application/json

{
  "stock": {
    "symbol": "NVDA",
    "name": "NVIDIA Corporation"
  }
}
```

#### Get Stock Price
```http
GET /api/stocks/:id/price
Authorization: Bearer <token>
```

### Wallets

#### List All Wallets
```http
GET /api/wallets
Authorization: Bearer <token>
```

#### Get Wallet Details
```http
GET /api/wallets/:id
Authorization: Bearer <token>
```

#### Refresh Wallet Balance
```http
PUT /api/wallets/:id/refresh_balance
Authorization: Bearer <token>
```

### Transactions

#### List Transactions
```http
GET /api/transactions
Authorization: Bearer <token>
```

#### Create Credit Transaction
```http
POST /api/transactions/credit
Authorization: Bearer <token>
Content-Type: application/json

{
  "target_wallet_id": 1,
  "amount": 500.00,
  "description": "Salary payment"
}
```

#### Create Debit Transaction
```http
POST /api/transactions/debit
Authorization: Bearer <token>
Content-Type: application/json

{
  "source_wallet_id": 1,
  "amount": 100.00,
  "description": "ATM withdrawal"
}
```

#### Create Transfer Transaction
```http
POST /api/transactions/transfer
Authorization: Bearer <token>
Content-Type: application/json

{
  "source_wallet_id": 1,
  "target_wallet_id": 2,
  "amount": 250.00,
  "description": "Transfer to team budget"
}
```

## Database Schema

```sql
-- Wallets (polymorphic)
wallets: id, owner_type, owner_id, balance, created_at, updated_at

-- Transactions (STI)
transactions: id, type, amount, source_wallet_id, target_wallet_id, description, created_at, updated_at

-- Users
users: id, name, email, created_at, updated_at

-- Teams
teams: id, name, description, created_at, updated_at

-- Stocks
stocks: id, symbol, name, created_at, updated_at

-- Sessions
sessions: id, user_id, token, expires_at, created_at, updated_at
```

## Testing

### Sample Requests

1. **Sign in** to get a token:
   ```bash
   curl -X POST http://localhost:3000/api/auth/sign_in \
     -H "Content-Type: application/json" \
     -d '{"email": "john@example.com"}'
   ```

2. **List wallets** (replace TOKEN with actual token):
   ```bash
   curl -X GET http://localhost:3000/api/wallets \
     -H "Authorization: Bearer TOKEN"
   ```

3. **Create a credit transaction**:
   ```bash
   curl -X POST http://localhost:3000/api/transactions/credit \
     -H "Authorization: Bearer TOKEN" \
     -H "Content-Type: application/json" \
     -d '{"target_wallet_id": 1, "amount": 1000, "description": "Initial deposit"}'
   ```

## LatestStockPrice Library

The `LatestStockPrice` library provides integration with the Latest Stock Price API:

```ruby
# Initialize with API key
api = LatestStockPrice.new(api_key)

# Get single stock price
price = api.price('AAPL')

# Get multiple stock prices
prices = api.prices('AAPL', 'GOOGL', 'MSFT')

# Get all stock prices
all_prices = api.price_all
```

## System Flow & Architecture

### Transaction Flow Diagram

```
NORMAL TRANSACTION FLOW (Automatic Balance Updates):

1. API Call (Create Transaction)
   ┌─────────────────────────────────┐
   │ POST /api/transactions/credit   │
   │ POST /api/transactions/debit    │
   │ POST /api/transactions/transfer │
   └─────────────┬───────────────────┘
                 │
2. Transaction Creation
   ┌─────────────▼───────────────────┐
   │ Credit.create_transaction()     │
   │ Debit.create_transaction()      │
   │ Transfer.create_transaction()   │
   └─────────────┬───────────────────┘
                 │
3. Database Transaction (ACID)
   ┌─────────────▼───────────────────┐
   │ ApplicationRecord.transaction   │
   │ do                              │
   │   create transaction record     │
   │   refresh_balance! ← AUTO       │
   │ end                             │
   └─────────────┬───────────────────┘
                 │
4. Balance Updated
   ┌─────────────▼───────────────────┐
   │ wallet.balance = calculated     │
   │ balance from transaction sum    │
   └─────────────────────────────────┘

MANUAL REFRESH FLOW (When Needed):

1. API Call (Manual Refresh)
   ┌─────────────────────────────────┐
   │ PUT /api/wallets/:id/refresh_   │
   │ balance                         │
   └─────────────┬───────────────────┘
                 │
2. Calculate from Transaction History
   ┌─────────────▼───────────────────┐
   │ calculated_balance =            │
   │   credits.sum - debits.sum      │
   └─────────────┬───────────────────┘
                 │
3. Update Stored Balance
   ┌─────────────▼───────────────────┐
   │ update!(balance:                │
   │   calculated_balance)           │
   └─────────────────────────────────┘
```

### Balance Update Triggers

| Trigger | When | Automatic? | Purpose |
|---------|------|------------|---------|
| **Transaction Creation** | After creating Credit/Debit/Transfer | ✅ Yes | Keep balance in sync |
| **Transaction Deletion** | After deleting any transaction | ✅ Yes | Recalculate balance |
| **Manual Refresh** | PUT /api/wallets/:id/refresh_balance | ❌ Manual | Fix inconsistencies |

### When to Use Manual Refresh

- **Data Corruption**: When stored balance doesn't match calculated balance
- **Bulk Imports**: After importing transactions that bypass Rails callbacks
- **Direct DB Changes**: When transactions are modified directly in database
- **Audit/Verification**: To ensure balance accuracy during system checks
- **System Recovery**: After database restoration or migration

### Transaction Validation Rules

```
Credit Transaction:
┌─────────────────┐    ┌─────────────────┐
│ External Source │───▶│ Target Wallet   │
│ (source = nil)  │    │ (must exist)    │
└─────────────────┘    └─────────────────┘

Debit Transaction:
┌─────────────────┐    ┌─────────────────┐
│ Source Wallet   │───▶│ External Dest   │
│ (must exist)    │    │ (target = nil)  │
└─────────────────┘    └─────────────────┘

Transfer Transaction:
┌─────────────────┐    ┌─────────────────┐
│ Source Wallet   │───▶│ Target Wallet   │
│ (must exist)    │    │ (must exist)    │
│ (≠ target)      │    │ (≠ source)      │
└─────────────────┘    └─────────────────┘
```

## Key Design Decisions

1. **Polymorphic Wallets**: Every entity automatically gets a wallet, extensible to new entity types
2. **STI for Transactions**: Clean inheritance hierarchy for different transaction types
3. **Balance Calculation**: Always calculated from transaction history for accuracy
4. **ACID Compliance**: Database transactions ensure data consistency
5. **Custom Authentication**: Simple session-based auth without external dependencies
6. **Comprehensive Validations**: Strict rules prevent invalid transactions

## Error Handling

The API returns consistent error responses:

```json
{
  "error": "Error message"
}
```

For validation errors:
```json
{
  "errors": ["Field is required", "Amount must be positive"]
}
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request