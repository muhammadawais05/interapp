# frozen_string_literal: true
require 'stripe'

class Users::RegistrationsController < Devise::RegistrationsController
  # before_action :configure_sign_up_params, only: [:create]
  # before_action :configure_account_update_params, only: [:update]

  skip_before_action :verify_authenticity_token, only: :create

  # GET /resource/sign_up
  def new
    @plan = params[:a] || ENV['DEFUALT_PRICE'] #By default plan is Freemium plan
    @amount = params[:pre] || ""
    @time = params[:time] || ""
    super
  end

  # POST /resource
  def create
    if params[:amount].blank?
      create_user_without_subscription
    else
      subscription = Integrations::StripeIntegration::CreateUser.new(card_parms, plan_params).perform
      if subscription[:success]
        create_user_plan(subscription)
        super
      else
        flash.now[:danger] = subscription[:message]
        @plan = params[:plan] || ENV['STARTER_PLAN_PRICE']
        @amount = params[:amount] || "14.99"
        @time = params[:time] || "month"
        render 'new'
      end
    end
  end

  # GET /resource/edit
  # def edit
  #   super
  # end

  # PUT /resource
  # def update
  #   super
  # end

  # DELETE /resource
  # def destroy
  #   super
  # end

  # GET /resource/cancel
  # Forces the session data which is usually expired after sign
  # in to be expired now. This is useful if the user wants to
  # cancel oauth signing in/up in the middle of the process,
  # removing all OAuth session data.
  # def cancel
  #   super
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  def plan_params
    params.permit(:plan, :amount, :time)
  end

  def card_parms
    params.require(:user).permit(:credit_card, :exp_date, :cvc, :postCode,  :email)
  end



  def sign_up_params
    params.require(:user)
          .permit(:first_name, :last_name, :email, :industry, :phone_number, :password)
          .merge(
            password_confirmation: params[:user][:password],
            stripe_customer_id: @customer_id,
            package: user_package_name,
            subscription_attributes: {
              subscription_id: @subscription.id,
              active: true,
              amount: params[:amount],
              plan_id: params[:plan],
              time: params[:time]
            }
          )
  end

  def sign_up_params_without_subscription
    params.require(:user).permit(:first_name, :last_name, :email, :password, :phone_number)
  end

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_account_update_params
  #   devise_parameter_sanitizer.permit(:account_update, keys: [:attribute])
  # end

  # The path used after sign up.
  # def after_sign_up_path_for(resource)
  #   super(resource)
  # end

  # The path used after sign up for inactive accounts.
  # def after_inactive_sign_up_path_for(resource)
  #   super(resource)
  # end

private

  def user_package_name
    case @plan_name
    when "Starter"
      "package_1"
    when "Business"
      "package_2"
    when "Professional"
      "package_3"
    when "Freemium"
      "package_4"
    end
  end

  def create_user_plan(subscription)
      @plan_name = Stripe::Product.retrieve(subscription[:subscription].plan.product).name
      @trail_code = "2N32D25"
      @subscription = subscription[:subscription]
      @customer_id = subscription[:customer_id]
      session[:subscription_id] = @subscription.id
      session[:customer_id] = @customer_id
      session[:pre] = params[:amount]
  end

  def create_user_without_subscription
    user = User.new(sign_up_params_without_subscription)
      if user.save
        session[:modal] = true
        sign_in user
        redirect_to projects_path
        flash[:notice] = "Welcome! You have signed up successfully. Please check your email, promotions/spam tab and click the validate link to complete sign up."
      else
        flash[:error] = user.errors.full_messages
        render 'new'
      end
  end
end
