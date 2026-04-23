class Api::V1::AuthController < Api::V1::ApiController
  skip_before_action :authenticate_token, only: [:create_temp_session, :sign_in, :sign_up, :resend_confirmation_email, :send_forgot_password, :social_login, :apple_login, :guest_login]

  before_action :user_by_email, only: :sign_in
  before_action :authenticate_temp_token, only: :resend_confirmation_email

  before_action :authenticate_from_app_token, only: [:social_login, :apple_login]

  def sign_in
    if @user.present? and @user.valid_password? create_params[:password]
      generate_token_and_reponse

    else
      render json: { success: false, error: "Invalid email or password" }, status: 403
    end
  end

  def create_temp_session
    user = TempUser.create

    render json: { token: user.api_token }, status: 200
  end

  def social_login
    @user = User.where(email: params[:email])
                .or(User.where(social_id: params[:social_id]))
                .first

    if @user.present?
      generate_token_and_reponse

    else
      @user = User.new social_login_params
      @user.skip_password_validation = true

      if @user.save!
        generate_token_and_reponse

      else
        render_error
      end
    end
  end

  def sign_up
    @user = User.new(sign_up_params)

    if @user.save
      generate_token_and_reponse

    else
      render_error
    end
  end

  def apple_login
    @user = User.find_by_apple_user_id params[:apple_user_id]

    if @user.present?
      generate_token_and_reponse
    else
      @user = User.new apple_login_params
      @user.skip_password_validation = true
      if @user.save
        generate_token_and_reponse
      else
        render_error
      end
    end
  end

  def guest_login
    @user = User.where(email: params[:email])
                .or(User.where(guest_user_device_id: params[:guest_user_device_id]))
                .first
                
    if @user.present?
      generate_token_and_reponse
    else
      @user = User.new guest_login_params
      @user.skip_password_validation = true
      if @user.save
        generate_token_and_reponse
      else
        render_error
      end
    end
  end

  def user_logged_in
    render json: { sucess: true, message: "logged in" }, status: 200
  end

  def sign_out
    current_user.update api_token: nil
    render json: { sucess: true }, status: 200
  end

  def resend_confirmation_email
    current_user(true).send_confirmation_instructions
    render json: "Confirmation email sent", status: 200
  end

  def send_forgot_password
    if params[:email].present?
      user = User.find_by_email params[:email]

      if user.present?
        user.send_reset_password_instructions
        render json: "Resend password instructions sent", status: 200
      else
        render json: "No account", status: 404
      end
    else
      render json: "Email required", status: 422
    end
  end

  private

  def render_error
    render json: { sucess: false, error: @user.errors.full_messages.first }, status: 403
  end

  def generate_token_and_reponse
    token = @user.generate_access_token
    render json: @user, serializer: ::UserSerializer::Base, meta: { token: token }, adapter: :json
  end

  def user_by_email
    @user = User.find_by_email(create_params[:email])
  end

  def social_login_params
    sign_up_params.merge(social_id: params[:social_id], email: params[:social_id] + "@interapp.com")
  end

  def sign_up_params
    full_name = params[:username]&.split(" ")
    first_name = full_name && full_name.first
    last_name = full_name && full_name.last

    params.permit(:email, :password, :password_confirmation)
      .merge(first_name: first_name || "", last_name: last_name || "", app_user: true)
  end

  def apple_login_params
    sign_up_params.merge(
      apple_user_id: params[:apple_user_id],
      email: params[:email].present? ? params[:email] : User.generate_email,
    )
  end

  def guest_login_params
    sign_up_params.merge(guest_user_device_id: params[:guest_user_device_id], email: params[:guest_user_device_id] + "@interapp.com")
  end

  def create_params
    params.permit(:email, :password)
  end
end
