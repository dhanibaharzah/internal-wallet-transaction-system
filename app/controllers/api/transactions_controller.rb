class Api::TransactionsController < ApplicationController
  # GET /api/transactions
  def index
    transactions = Transaction.includes(:source_wallet, :target_wallet)
                             .order(created_at: :desc)
                             .limit(params[:limit] || 50)

    render json: {
      transactions: transactions.map(&method(:format_transaction))
    }
  end

  # GET /api/transactions/:id
  def show
    transaction = find_transaction
    return unless transaction

    render json: {
      transaction: format_transaction(transaction)
    }
  end

  # POST /api/transactions/credit
  def credit
    wallet = find_wallet(params[:target_wallet_id])
    return unless wallet

    transaction = Credit.create_transaction(
      target_wallet: wallet,
      amount: params[:amount],
      description: params[:description]
    )

    render json: {
      message: 'Credit transaction created successfully',
      transaction: format_transaction(transaction)
    }, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render_validation_errors(e.record)
  rescue StandardError => e
    render_error("Failed to create credit transaction: #{e.message}")
  end

  # POST /api/transactions/debit
  def debit
    wallet = find_wallet(params[:source_wallet_id])
    return unless wallet

    transaction = Debit.create_transaction(
      source_wallet: wallet,
      amount: params[:amount],
      description: params[:description]
    )

    render json: {
      message: 'Debit transaction created successfully',
      transaction: format_transaction(transaction)
    }, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render_validation_errors(e.record)
  rescue StandardError => e
    render_error("Failed to create debit transaction: #{e.message}")
  end

  # POST /api/transactions/transfer
  def transfer
    source_wallet = find_wallet(params[:source_wallet_id])
    target_wallet = find_wallet(params[:target_wallet_id])
    return unless source_wallet && target_wallet

    transaction = Transfer.create_transaction(
      source_wallet: source_wallet,
      target_wallet: target_wallet,
      amount: params[:amount],
      description: params[:description]
    )

    render json: {
      message: 'Transfer transaction created successfully',
      transaction: format_transaction(transaction)
    }, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render_validation_errors(e.record)
  rescue StandardError => e
    render_error("Failed to create transfer transaction: #{e.message}")
  end

  private

  def find_transaction
    Transaction.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Transaction not found', :not_found)
    nil
  end

  def find_wallet(wallet_id)
    return nil if wallet_id.blank?

    Wallet.find(wallet_id)
  rescue ActiveRecord::RecordNotFound
    render_error('Wallet not found', :not_found)
    nil
  end

  def format_transaction(transaction)
    {
      id: transaction.id,
      type: transaction.type,
      amount: transaction.amount,
      description: transaction.description,
      created_at: transaction.created_at,
      source_wallet: transaction.source_wallet ? {
        id: transaction.source_wallet.id,
        owner_type: transaction.source_wallet.owner_type,
        owner_id: transaction.source_wallet.owner_id
      } : nil,
      target_wallet: transaction.target_wallet ? {
        id: transaction.target_wallet.id,
        owner_type: transaction.target_wallet.owner_type,
        owner_id: transaction.target_wallet.owner_id
      } : nil
    }
  end
end
