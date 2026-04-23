class Api::V1::ApiController < ActionController::API
  extend Responders::ControllerMethod
  before_action :authenticate_token
  respond_to :json

  protected

  def authenticate_temp_token
    render json: { error: "Invalid Token" }, status: 401 if authorization_token.nil? or current_user(true).nil?
  end

  def authenticate_from_app_token
    render json: { error: "Invalid Token" }, status: 401 if authorization_token.nil? || authorization_token != ENV["API_AUTH_TOKEN"]
  end

  def authenticate_token
    render json: { error: "Invalid Token" }, status: 401 if authorization_token.nil? or current_user.nil?
  end

  def current_user temp=false
    @current_user ||= User.find_by(api_token: authorization_token, api_token_temp: temp) #|| TempUser.find_by(api_token: authorization_token)
  end

  def authorization_token
    request&.headers["Authorization"]&.split("Bearer ")&.last
  end
end
