require 'stripe'
class PaymentsController < ApplicationController
  authorize_resource except: :stripe_webhook
  skip_before_action :verify_authenticity_token, only: :stripe_webhook
  skip_before_action :authenticate_user!, only: :stripe_webhook

  def pay
    create_token
  end

  def create
    update_user
    payment = create_charge
    session[:payment_success] = payment.id

    render json: { success: true }.to_json, status: 200
  end

  def stripe_webhook
    webhook_log = WebhookLog.create wehbook_name: "Strip", params: params
    UserJobs::HandleStripeWebhook.perform_async webhook_log.id

    render body: nil, status: 200
  end

  def check_promo
    promo = Promotion.find_by_code params[:promo_code]
    render json: { amount: promo&.amount }.to_json, status: 200
  end

  private

    def create_token
      card = Stripe::Token.create({
        card:
        { number: card_parms[:credit_card],
        exp_month: card_parms[:exp_month],
        exp_year: card_parms[:exp_year],
        cvc: card_parms[:cvc],
        address_zip: card_parms[:zipCode] },
      })
      create_source card
    end

    def create_source card
      card_source = Stripe::Customer.create_source(
        current_user.stripe_customer_id,
        {source: card.id}
      )
      charge_create card_source
    end

    def charge_create card_source
      charge = Stripe::Charge.create({
        amount: card_parms[:amount].to_i*100,
        source: card_source.id,
        currency: 'usd',
        customer: current_user.stripe_customer_id,
        statement_descriptor_suffix: 'INTERAPP'
      })
      save_transection charge
    end

    def save_transection charge
      if charge
        trans = Transection.create(user_id: current_user.id,charge_id: charge.id, amount_captured: charge.amount_captured/100)
        current_user.add_user_balance trans.amount_captured
        flash[:success] = "Transection completed successfully"
        redirect_to root_path
      else
        render json: { success: false, error: "Error occure while creating the charge" }, status: 403
      end
    end

    def update_user
      if current_user.stripe_customer_id.present?
        current_user.update_stripe_token params[:token]
      else
        current_user.register_on_stripe params[:token]
      end
      current_user.update(package: payment_params[:package], current_period_end: Date.today + 1.month)
    end

    def create_charge
      promo = Promotion.find_by_code params[:promo_code]
      current_user.user_promotions.create(promotion_id: promo.id) if promo.present?

      amount = calculate_amount promo
      charge = Stripe::Charge.create({amount: amount, currency: 'usd', customer: current_user.stripe_customer_id, statement_descriptor_suffix: 'INTERAPP'})

      subscription = Stripe::Subscription.create({
        customer: current_user.stripe_customer_id,
        items: [{plan: current_user.user_plan }],
      })

      current_user.update stripe_subscription_id: subscription["id"]
      current_user.payments.create amount: payment_params[:amount].to_i * 100, response: charge.to_json
    end

    def payment_params
      params.permit(:package, :token, :amount, :promo_code)
    end

    def calculate_amount promo=nil
      amount = eval("Stripe::Plans::#{payment_params[:package].gsub('_', '').upcase}").amount
      amount += payment_params[:amount].to_f
      amount -= promo.amount if promo.present?

      (amount * 100).ceil
    end

    def card_parms
      params.permit(:credit_card, :exp_month, :exp_year, :cvc, :zipCode, :amount)
    end

end
