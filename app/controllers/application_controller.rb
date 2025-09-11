class ApplicationController < ActionController::API
  before_action :authenticate_user

  attr_reader :current_user, :current_session

  protected

  def authenticate_user
    token = request.headers['Authorization']&.gsub(/^Bearer\s/, '')

    if token.blank?
      render_unauthorized('Authorization token required')
      return
    end

    @current_session = Session.joins(:user).active.find_by(token: token)

    if @current_session.nil?
      render_unauthorized('Invalid or expired token')
      return
    end

    @current_user = @current_session.user
  end

  def render_unauthorized(message = 'Unauthorized')
    render json: { error: message }, status: :unauthorized
  end

  def render_error(message, status = :unprocessable_entity)
    render json: { error: message }, status: status
  end

  def render_validation_errors(object)
    render json: { errors: object.errors.full_messages }, status: :unprocessable_entity
  end
end
