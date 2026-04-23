class AddPaymentStatusToUser < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :payment_status, :integer
  end
end
