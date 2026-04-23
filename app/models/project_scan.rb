class ProjectScan < ApplicationRecord
  belongs_to :project
  has_one :user, through: :project

  enum current_package: { package_1: 0, package_2: 1, package_3: 2, package_4: 3 }
end
