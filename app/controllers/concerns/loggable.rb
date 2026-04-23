module Loggable
  extend ActiveSupport::Concern

  included do
    has_many :integration_logs, as: :loggable, dependent: :nullify
  end
end
