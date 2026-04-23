class AddGuestUserIdToUsers < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :guest_user_device_id, :string
  end
end
