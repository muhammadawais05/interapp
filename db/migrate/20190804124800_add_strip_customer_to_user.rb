class AddStripCustomerToUser < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :stripe_customer_id, :string, limit: 50
  end
end
