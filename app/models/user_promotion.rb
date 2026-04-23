class UserPromotion < ApplicationRecord
  belongs_to :user
  belongs_to :promotion

  validates_uniqueness_of :user_id, scope: :promotion_id
end
