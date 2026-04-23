Rails.application.routes.draw do
  require 'sidekiq/web'
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  authenticate :admin_user do
    mount Sidekiq::Web, at: 'admin/sidekiq'
  end

  root to: 'projects#index'
  get "status_check" => "welcome#status_check"

  get '/users' => redirect("users/sign_up")

  devise_for :users,
    controllers: {
      registrations: "users/registrations"
    } do
  end

  resources :public, only: [] do
    collection do
      post :send_email
    end
  end

  resources :subscriptions, only: [] do 
    member do
      post :update
      post :cancel
    end
  end

  resources :projects do
    member do
      post :archive
      post :pause
    end
    collection do
      get :coming_soon
      get :check_name
    end
  end

  resources :commons, only: [] do
    collection do
      get :tutorials
      get :share_campaigns
      get :animations
    end
  end

  resources :payments, only: [:create, :index] do
    collection do
      post :stripe_webhook
      get :check_promo
      post :pay
    end
  end

  resources :users, only: [ :new, :create, :update]do
    member do
      get :settings
      post :switch_subscription
      post :card_update
    end
  end

  namespace :api, defaults: { format: 'json' }do
    namespace :v1 do
      post 'auth/sign_in' => 'auth#sign_in', :as => 'user'
      post 'auth/sign_up' => 'auth#sign_up'
      get 'auth/logged_in' => 'auth#user_logged_in'
      post 'auth/sign_out' => 'auth#sign_out'
      post 'auth/resend_confirmation_email' => 'auth#resend_confirmation_email'
      post 'auth/send_forgot_password' => 'auth#send_forgot_password'
      post 'auth/social_login' => 'auth#social_login'
      post 'auth/create_temp_session' => 'auth#create_temp_session'
      post 'auth/apple_login' => 'auth#apple_login'
      post 'auth/guest_login' => 'auth#guest_login'

      resources :users, only: [] do
        collection do
          post :delete_user
          post :update
          post :get_score
          post :add_score
        end
      end

      resources :projects, only: [] do
        member do
          get :get_image
          get :image_scan
        end
      end
    end
  end
end
