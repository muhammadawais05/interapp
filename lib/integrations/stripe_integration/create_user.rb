module Integrations
  module StripeIntegration
    class CreateUser
      require "stripe"

      def initialize(card_params, plan_params)
        @card_params = card_params
        @spliting_expiry = card_params[:exp_date].split("/")
        @expiry_month = @spliting_expiry[0] 
        @expiry_year = @spliting_expiry[1]
        @plan_params = plan_params
        @plan_price = plan_params[:plan]
      end

      def perform
        begin
          payment = create_payment_method
          customer = create_customer
          attach_customer_payment payment.id, customer.id
          subscription = create_subscription customer.id

          {
            success: true,
            subscription: subscription,
            customer_id: customer.id,
          }
        rescue Stripe::StripeError => e
          { success: false, message: e.error.message }
        end
      end

      private
      def create_subscription(customer_id)
        params = {
          customer: customer_id,
          items: [get_price],
        }
        if @plan_price == ENV['DEFUALT_PRICE']
          params[:trial_end] = (Time.now + 1.minute).to_i
        else
          params[:trial_end] = (Time.now + 15.days).to_i
        end
        Stripe::Subscription.create(params)
      end

      def get_price
        price_list = Stripe::Price.list
        price_list_object = price_list.data.select { |p| p.unit_amount == (@plan_params[:amount].to_f * 100).round() }.first
        { :price => price_list_object.id }
      end

      def attach_customer_payment(payment_id, customer_id)
        response = Stripe::PaymentMethod.attach(
          payment_id,
          {
            customer: customer_id,
          }
        )

        Stripe::Customer.update(
          customer_id,
          invoice_settings: {
            default_payment_method: payment_id,
          },
        )
      end

      def create_customer
        Stripe::Customer.create(
          {
            email: @card_params[:email],
            description: "First Test Customer (created for API docs)",
          }
        )
      end

      def create_source(card_brand, customer_id)
        Stripe::Customer.create_source(
          customer_id,
          { source: "tok_" + card_brand },
        )
      end

      def create_payment_method
        Stripe::PaymentMethod.create(
          {
            type: "card",
            card: {
              number: @card_params[:credit_card],
              exp_month: @expiry_month,
              exp_year: @expiry_year,
              cvc: @card_params[:cvc],
            },
          }
        )
      end
    end
  end
end
