require_relative 'boot'

require 'rails/all'

Bundler.require(*Rails.groups)

module InterApp
  class Application < Rails::Application
    config.app_generators.scaffold_controller :responders_controller

    config.load_defaults 5.2
    config.eager_load_paths += ["#{config.root}/lib"]

    ENV['RAILS_ADMIN_THEME'] = 'material'
    config.assets.precompile += %w[*.png *.jpg *.jpeg *.gif]

    config.stripe.endpoint = "/payment/stripe_webhook"

    config.stripe.secret_key = ENV["STRIPE_SECRET_KEY"]
    config.stripe.publishable_key = ENV["STRIPE_PUBLISH_KEY"]

    config.action_controller.forgery_protection_origin_check = false
  end
end
