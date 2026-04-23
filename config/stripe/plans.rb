# This file contains descriptions of all your stripe plans

# Example
# Stripe::Plans::PRIMO #=> 'primo'

Stripe.plan :package1 do |plan|
  plan.name = 'Package 1'
  plan.amount = 995
  plan.currency = 'usd'
  plan.interval = 'month'
end

Stripe.plan :package2 do |plan|
  plan.name = 'Package 2'
  plan.amount = 3995
  plan.currency = 'usd'
  plan.interval = 'month'
end

Stripe.plan :package3 do |plan|
  plan.name = 'Package 3'
  plan.amount = 9995
  plan.currency = 'usd'
  plan.interval = 'month'
end

Stripe.plan :package4 do |plan|
  plan.name = 'Package 4'
  plan.amount = 0.00
  plan.currency = 'usd'
  plan.interval = 'month'
end

# Once you have your plans defined, you can run

#   rake stripe:prepare

# This will export any new plans to stripe.com so that you can
# begin using them in your API calls.
