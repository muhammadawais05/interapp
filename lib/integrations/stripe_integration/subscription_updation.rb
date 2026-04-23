module  Integrations
    module StripeIntegration
      class SubscriptionUpdation
        require 'stripe'

        def initialize user, price
          @user = user
          @subscription_id = user.subscription.subscription_id
          @price = price
          @price_id = get_price price
        end

        def update
          response = stripe_subscription
          update_user response
          update_subscription response
        end

        private

        def update_subscription response
          @user.subscription.update(
            subscription_id: response.id, 
            time: response.items.data[0].plan.interval, 
            amount: @price, 
            active: true
          )
        end

        def update_user response
          @user.update(
            current_period_end: (Time.at(response.current_period_end).to_date),
            package: @user.user_package(@price)
          )
        end

        def stripe_subscription
          @user.subscription.active ? update_user_subscription : create_user_subscription
        end

        def update_user_subscription
          subscription = Stripe::Subscription.retrieve(@subscription_id)
          Stripe::Subscription.update(
            subscription.id,
            {
              cancel_at_period_end: false,
              proration_behavior: 'create_prorations',
              trial_end: trial_end_duration,
              items: [
                {
                  id: subscription.items.data[0].id,
                  price: @price_id
                }
              ]
            }
          )
        end

        def create_user_subscription
          Stripe::Subscription.create({
            customer: @user.stripe_customer_id,
            items: [
                {price: @price_id},
                ],
            }
          )
        end

        def get_price price
          price_list = Stripe::Price.list
          price_list_object = price_list.data.select { |p| p.unit_amount == (price.to_f*100).round() && p.recurring.interval == 'month' }.first
          price_id = price_list_object.id
          price_id
        end

        def trial_end_duration
           @user.previous_package == "package_4" ? (Time.now + 1.minutes).to_i : (@user.created_at + 15.days).to_i
        end
      end
  end
end 
