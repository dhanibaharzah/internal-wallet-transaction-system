class Api::WalletsController < ApplicationController
  # GET /api/wallets
  def index
    wallets = Wallet.includes(:owner).all

    render json: {
      wallets: wallets.map do |wallet|
        {
          id: wallet.id,
          balance: wallet.balance,
          calculated_balance: wallet.calculated_balance,
          owner: {
            id: wallet.owner.id,
            type: wallet.owner_type,
            name: wallet.owner.respond_to?(:name) ? wallet.owner.name : wallet.owner.try(:symbol)
          }
        }
      end
    }
  end

  # GET /api/wallets/:id
  def show
    wallet = find_wallet

    render json: {
      wallet: {
        id: wallet.id,
        balance: wallet.balance,
        calculated_balance: wallet.calculated_balance,
        owner: {
          id: wallet.owner.id,
          type: wallet.owner_type,
          name: wallet.owner.respond_to?(:name) ? wallet.owner.name : wallet.owner.try(:symbol)
        },
        recent_transactions: wallet.transactions.limit(10).map do |transaction|
          {
            id: transaction.id,
            type: transaction.type,
            amount: transaction.amount,
            description: transaction.description,
            created_at: transaction.created_at
          }
        end
      }
    }
  end

  # PUT /api/wallets/:id/refresh_balance
  def refresh_balance
    wallet = find_wallet
    wallet.refresh_balance!

    render json: {
      message: 'Balance refreshed successfully',
      wallet: {
        id: wallet.id,
        balance: wallet.balance,
        calculated_balance: wallet.calculated_balance
      }
    }
  end

  private

  def find_wallet
    Wallet.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Wallet not found', :not_found)
    nil
  end
end
