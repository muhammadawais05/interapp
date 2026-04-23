class CustomLink < ApplicationRecord
  belongs_to :project
  has_one_attached :icon, dependent: :destroy
end
