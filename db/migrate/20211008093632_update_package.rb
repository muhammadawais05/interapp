class UpdatePackage < ActiveRecord::Migration[5.2]
  def change
    remove_column :users, :package
    add_column :users, :package, :integer
  end
end
