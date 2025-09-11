class Api::StocksController < ApplicationController
  # GET /api/stocks
  def index
    stocks = Stock.includes(:wallet).all

    render json: {
      stocks: stocks.map do |stock|
        {
          id: stock.id,
          symbol: stock.symbol,
          name: stock.name,
          wallet: {
            id: stock.wallet.id,
            balance: stock.wallet.balance
          }
        }
      end
    }
  end

  # GET /api/stocks/:id
  def show
    stock = find_stock
    return unless stock

    render json: {
      stock: {
        id: stock.id,
        symbol: stock.symbol,
        name: stock.name,
        wallet: {
          id: stock.wallet.id,
          balance: stock.wallet.balance,
          calculated_balance: stock.wallet.calculated_balance
        }
      }
    }
  end

  # POST /api/stocks
  def create
    stock = Stock.new(stock_params)

    if stock.save
      render json: {
        message: 'Stock created successfully',
        stock: {
          id: stock.id,
          symbol: stock.symbol,
          name: stock.name,
          wallet: {
            id: stock.wallet.id,
            balance: stock.wallet.balance
          }
        }
      }, status: :created
    else
      render_validation_errors(stock)
    end
  end

  # PUT /api/stocks/:id
  def update
    stock = find_stock
    return unless stock

    if stock.update(stock_params)
      render json: {
        message: 'Stock updated successfully',
        stock: {
          id: stock.id,
          symbol: stock.symbol,
          name: stock.name
        }
      }
    else
      render_validation_errors(stock)
    end
  end

  # GET /api/stocks/:id/price
  def price
    stock = find_stock
    return unless stock

    begin
      # Check if API key is available
      api_key = ENV['RAPIDAPI_KEY']
      Rails.logger.info "API Key present: #{api_key.present?}, Value: #{api_key&.[](0, 10)}..."

      if api_key.present?
        stock_price_api = LatestStockPrice.new(api_key)
        price_data = stock_price_api.price(stock.symbol)
      else
        # Mock data for testing when API key is not available
        price_data = {
          symbol: stock.symbol,
          price: (100 + rand(900)).round(2),
          change: (rand(20) - 10).round(2),
          change_percent: (rand(10) - 5).round(2),
          last_updated: Time.current.iso8601,
          note: "Mock data - Set RAPIDAPI_KEY environment variable for real data"
        }
      end

      render json: {
        stock: {
          id: stock.id,
          symbol: stock.symbol,
          name: stock.name
        },
        price_data: price_data
      }
    rescue StandardError => e
      render_error("Failed to fetch stock price: #{e.message}")
    end
  end

  # GET /api/stocks/debug_env
  def debug_env
    render json: {
      rapidapi_key_present: ENV['RAPIDAPI_KEY'].present?,
      rapidapi_key_length: ENV['RAPIDAPI_KEY']&.length,
      rapidapi_key_preview: ENV['RAPIDAPI_KEY']&.[](0, 10),
      all_env_keys: ENV.keys.grep(/RAPID/i)
    }
  end

  private

  def find_stock
    Stock.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Stock not found', :not_found)
    nil
  end

  def stock_params
    params.require(:stock).permit(:symbol, :name)
  end
end
