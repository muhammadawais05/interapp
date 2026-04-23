module UserJobs
  class HandleStripeWebhook
    include Sidekiq::Worker
    sidekiq_options retry: 3
    attr_accessor :user

    def perform webhook_id
      webhook_log = WebhookLog.find webhook_id
      object = webhook_log.params
      load_user object["data"]["object"]["customer"]

      case object["type"]
        when "invoice.payment_succeeded"
          @user.update current_period_end: Date.today + 1.month, payment_status: "success"

        when "invoice.payment_failed"
          @user.update payment_status: "failed"
          @user.subscription.update active: false

        when "invoice.payment_action_required"
          @user.update payment_status: "action_required"
        end
    end

    private
      def load_user stripe_customer_id
        @user = User.find_by_stripe_customer_id stripe_customer_id
      end
  end
end
