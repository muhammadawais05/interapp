class AddParametersToUser < ActiveRecord::Migration[5.2]
  def change
    remove_column :users, :name, :string
    add_column :users, :first_name, :string
    add_column :users, :last_name, :string
    add_column :users, :industry, :string
    add_column :users, :country, :string
    add_column :users, :phone_number, :string
  end
end
