class IntegrationLog < ApplicationRecord
  belongs_to :loggable, polymorphic: true
  serialize :request
  serialize :response
end
