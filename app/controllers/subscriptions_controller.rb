require 'stripe'

class SubscriptionsController < ApplicationController
  def update
    current_user.update(previous_package: current_user.package)
    if params[:package] != '0'
      Integrations::StripeIntegration::SubscriptionUpdation.new(current_user,
                                                                params[:package]).update
    end
    if params[:balance].present?
      payment = charge_user
      if payment.status == 'succeeded'
        update_user payment
      else
        redirect_to settings_user_path, notice: 'Payement pending'
      end
    end
    activate_recent_campaigns
    redirect_to projects_path
  rescue Stripe::StripeError => e
    flash[:danger] = e.error.message
    redirect_to settings_user_path
  end

  def cancel
    user = User.find(params[:id])
    if Stripe::Subscription.retrieve(user.subscription.subscription_id)[:status] != 'canceled'
      Stripe::Subscription.delete(user.subscription.subscription_id)
      user.subscription.update(active: false)
      sign_out_and_redirect(current_user)
    else
      user.subscription.update(active: false)
      flash[:danger] = 'Subscription does not exist.'
      redirect_to settings_user_path
    end
  end

  private

  def charge_user
    customer = Stripe::Customer.retrieve(current_user.stripe_customer_id)
    Stripe::PaymentIntent.create({
                                   amount: (params[:balance].to_i * 100),
                                   currency: 'usd',
                                   customer: current_user.stripe_customer_id,
                                   payment_method: customer.invoice_settings.default_payment_method,
                                   confirm: true,
                                   statement_descriptor_suffix: 'INTERAPP'
                                 })
  end

  def update_user(response)
    current_user.payments.create amount: params[:balance].to_i * 100, response: response.to_json
  end

  def activate_recent_campaigns
    @package_limit = current_user.account_campaign_limit.infinite? == 1 ? 50 : current_user.account_campaign_limit
    recent_projects = current_user.projects.order('created_at desc').limit(@package_limit)
    @project_count = current_user.projects.count
    return unless @project_count > @package_limit

    current_user.projects.update_all(status: 'paused')
    ProjectJobs::DeactivateAllTargets.perform_in(1.second, current_user.id)
    recent_projects.each do |project|
      project.update(status: 'active')
      ::Integrations::Vuforia.new(project).deativate_target
    end
  end
end