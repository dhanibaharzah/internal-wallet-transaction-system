class Api::UsersController < ApplicationController
  # GET /api/users
  def index
    users = User.includes(:wallet).all

    render json: {
      users: users.map do |user|
        {
          id: user.id,
          name: user.name,
          email: user.email,
          wallet: {
            id: user.wallet.id,
            balance: user.wallet.balance
          }
        }
      end
    }
  end

  # GET /api/users/:id
  def show
    user = find_user
    return unless user

    render json: {
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        wallet: {
          id: user.wallet.id,
          balance: user.wallet.balance,
          calculated_balance: user.wallet.calculated_balance
        }
      }
    }
  end

  # POST /api/users
  def create
    user = User.new(user_params)

    if user.save
      render json: {
        message: 'User created successfully',
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          wallet: {
            id: user.wallet.id,
            balance: user.wallet.balance
          }
        }
      }, status: :created
    else
      render_validation_errors(user)
    end
  end

  # PUT /api/users/:id
  def update
    user = find_user
    return unless user

    if user.update(user_params)
      render json: {
        message: 'User updated successfully',
        user: {
          id: user.id,
          name: user.name,
          email: user.email
        }
      }
    else
      render_validation_errors(user)
    end
  end

  private

  def find_user
    User.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('User not found', :not_found)
    nil
  end

  def user_params
    params.require(:user).permit(:name, :email)
  end
end
