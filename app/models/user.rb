class User < ApplicationRecord
  attr_accessor :skip_password_validation, :app_user

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d\-.]+\.[a-z]+\z/i
  validates :email, presence: true, length: { maximum: 255 }, format: { with: VALID_EMAIL_REGEX }, uniqueness: true

  include Loggable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable

  has_many :projects
  has_many :project_scans, through: :projects
  has_many :payments
  has_many :user_promotions
  has_many :transections
  has_one :subscription
  accepts_nested_attributes_for :subscription

  after_create :create_subscriber

  enum package: { package_1: 0, package_2: 1, package_3: 2, package_4: 3 }
  enum payment_status: { success: 0, failed: 1, action_required: 2 }

  def deduct_user_balance(amount)
    update(balance: balance - amount)
  end

  def add_user_balance(amount)
    update(balance: balance + amount)
  end

  def active_for_authentication?
    super and !disabled
  end

  def balance_dollar
    balance / 100
  end

  def disable!
    update_column :disabled, true
  end

  def enable!
    update_column :disabled, false
  end

  def has_zero_balance?
    balance_dollar <= 0
  end

  def conditional_pause_all_projects
    available_balance = Stripe::Balance.retrieve.available.first.first[1]
    package_cost = subscription&.amount
    unless !ApplicationController.helpers.valid_trail(self) && (has_zero_balance? || available_balance < package_cost)
      return
    end

    projects.update_all(status: 'paused')
    ProjectJobs::DeactivateAllTargets.perform_in(1.second, id)
  end

  def generate_access_token(temp = false)
    update! api_token: SecureRandom.hex, api_token_temp: temp
    api_token
  end

  def self.generate_username
    "user#{SecureRandom.hex(5)}"
  end

  def self.generate_email
    email = "user#{SecureRandom.hex(5)}@noreply.com"
    email = "user#{SecureRandom.hex(5)}@noreply.com" while User.find_by_email(email).present?
    email
  end

  def user_plan
    package.gsub('_', '')
  end

  def register_on_stripe(token)
    request = {
      source: token,
      email: email
    }
    customer = Stripe::Customer.create(request)
    IntegrationLog.create(request: request, response: customer.to_json, api_name: 'Stripe', action: 'Register User',
                          loggable_id: id, loggable_type: 'User')

    update stripe_customer_id: customer.id
  end

  def update_stripe_token(token)
    request = { source: token }
    customer = Stripe::Customer.update(stripe_customer_id, request)
    IntegrationLog.create(request: request, response: customer.to_json, api_name: 'Stripe',
                          action: 'Update User By Token', loggable_id: id, loggable_type: 'User')
  end

  def amount_per_experince
    case package
    when 'package_1'
      10
    when 'package_2'
      5
    when 'package_3'
      3
    when 'package_4'
      20
    end
  end

  def user_package_name
    case package
    when 'package_1'
      'STARTER'
    when 'package_2'
      'BUSINESS'
    when 'package_3'
      'PROFESSIONAL'
    when 'package_4'
      'FREEMIUM'
    end
  end

  def user_package(amount)
    case amount
    when '14.99'
      'package_1'
    when '39.99'
      'package_2'
    when '99.99'
      'package_3'
    when '0.00'
      'package_4'
    end
  end

  def account_campaign_limit
    case package
    when 'package_1'
      3
    when 'package_2'
      20
    when 'package_3'
      Float::INFINITY
    when 'package_4'
      1
    end
  end

  def account_limit_available?
    account_campaign_limit > projects.where(status: 'active').count
  end

  private

  def create_subscriber
    ::Integrations::MpzMail.new.create_user self
  end

  protected

  def password_required?
    return false if skip_password_validation

    super
  end
end
