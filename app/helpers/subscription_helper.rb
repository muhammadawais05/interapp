module SubscriptionHelper
  def check_plan_id(user)
    user.subscription ? user.subscription&.plan_id : ENV['DEFUALT_PRICE']
  end

  def check_plan_amount(user)
    user.subscription ? user.subscription&.amount : 0.00
  end

  def check_plan_time(user)
    user.subscription ? user.subscription&.time : "month"
  end
end