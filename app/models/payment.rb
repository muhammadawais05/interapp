class Payment < ApplicationRecord
  belongs_to :user
  after_create :update_user_blanace

  private
  def update_user_blanace
    self.user.update(balance: self.user.balance + self.amount)
  end
end
