class Api::AuthController < ApplicationController
  skip_before_action :authenticate_user, only: [:sign_in]

  # POST /api/auth/sign_in
  def sign_in
    user = User.find_by(email: params[:email])

    if user.nil?
      render_error('User not found', :not_found)
      return
    end

    # Clean up expired sessions
    Session.cleanup_expired

    # Create new session
    session = Session.create_for_user(user)

    render json: {
      message: 'Signed in successfully',
      token: session.token,
      expires_at: session.expires_at,
      user: {
        id: user.id,
        name: user.name,
        email: user.email
      }
    }, status: :ok
  rescue StandardError => e
    render_error("Failed to create session: #{e.message}")
  end

  # DELETE /api/auth/sign_out
  def sign_out
    current_session.destroy if current_session
    render json: { message: 'Signed out successfully' }, status: :ok
  end

  # GET /api/auth/profile
  def profile
    render json: {
      user: {
        id: current_user.id,
        name: current_user.name,
        email: current_user.email,
        wallet_balance: current_user.wallet.balance
      }
    }
  end
end
