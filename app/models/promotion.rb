class Promotion < ApplicationRecord
  validates :code, presence: true
  validates :code, uniqueness: true
  after_initialize :generate_code
  has_many :user_promotions

  private
    def generate_code
      return unless self.new_record?

      letters = ('A'..'Z').to_a
      digits = (0..9).to_a
      self.code = "#{letters.sample(2).join}#{digits.sample(6).join}"
    end
end
