class AddPreviousPackageToUsers < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :previous_package, :string
  end
end
