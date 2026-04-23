class UsersController < ApplicationController
  authorize_resource
  before_action :load_card_details, only: [:settings]

  def settings
  end

  def update
    if current_user.update_without_password(user_params)
      if password_params[:password].present? and password_params[:password_confirmation].present?
        if current_user.update_with_password(password_params)
          bypass_sign_in current_user
          flash[:success] = "User information updated successfully."
        end
      else
        flash[:success] = "User information updated successfully."
      end
    end
    render :settings
  end

  def switch_subscription
    if current_user.stripe_subscription_id.present?
      customer = Stripe::Customer.retrieve(current_user.stripe_customer_id)
      customer.subscriptions.retrieve(current_user.stripe_subscription_id).delete
      current_user.update stripe_subscription_id: nil

    else
      subscription = Stripe::Subscription.create({
        customer: current_user.stripe_customer_id,
        items: [{plan: current_user.user_plan }],
      })
      current_user.update stripe_subscription_id: subscription["id"]
    end

    redirect_to action: :settings
  end

  def card_update
    if current_user.subscription.nil?
      create_stripe_subscrtiption
    else
      spliting_expiry = params[:exp_date].split('/')
      exp_month = spliting_expiry[0]
      exp_year = spliting_expiry[1]
      response = create_payment_method(exp_month, exp_year)
      res = attach_customer_payment_method response
      res ? flash[:notice] = "Card details updated" : flash[:error] = "#{response[:message]} Please provide the correct card details to proceed."
    end
    redirect_to settings_user_path
  end


  private
    def user_params
      params.require(:user).permit(:first_name, :last_name, :email, :phone_number)
    end

    def password_params
      params.require(:user).permit(:password, :password_confirmation)
    end

    def create_stripe_subscrtiption
      subscription = Integrations::StripeIntegration::CreateUser.new(card_params, freemium_plan_params).perform
      if subscription[:success]
        @plan_name = Stripe::Product.retrieve(subscription[:subscription].plan.product).name
        @trail_code = "2N32D25"
        @subscription = subscription[:subscription]
        @customer_id = subscription[:customer_id]
        Subscription.create(user_id: current_user.id, subscription_id: @subscription.id, active: true, amount: params[:amount], plan_id: ENV['DEFUALT_PRICE'] )
        current_user.update(stripe_customer_id: subscription[:customer_id], package: "package_4" )
        flash[:notice] = "Card details added"
      else
        @plan = params[:plan] || ENV['DEFUALT_PRICE']
        @amount = params[:amount] || "0.00"
        @time = params[:time] || "month"
        flash[:error] = subscription[:message]
      end
    end


    def create_payment_method exp_month, exp_year
      begin
        res = Stripe::PaymentMethod.create({
          type: 'card',
          card: {
            number: params[:credit_card],
            exp_month: exp_month,
            exp_year: exp_year,
            cvc: params[:cvv],
          },})
      rescue Stripe::StripeError => e
         res =  { success: false, message: e.error.message }
      end
      res
    end

    def attach_customer_payment_method response
      return unless response[:id]
      Stripe::PaymentMethod.attach(response.id,{customer: current_user.stripe_customer_id},)
      Stripe::Customer.update(
        current_user.stripe_customer_id,
        {invoice_settings: {default_payment_method: response.id},
      })
    end

    def load_card_details
      return if current_user.subscription.nil?
      customer = Stripe::Customer.retrieve(current_user.stripe_customer_id)
      payment_method = Stripe::PaymentMethod.retrieve(customer.invoice_settings.default_payment_method)
      @exp_month = payment_method.card.exp_month
      @exp_year = payment_method.card.exp_year
      @last4 = payment_method.card.last4
    end

    def freemium_plan_params
       params.permit(:plan, :amount, :time)
    end

    def card_params
      params.permit(:credit_card, :exp_date, :cvv, :zip, :id).merge(email: current_user.email)
    end

end
