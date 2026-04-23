class AddTokenInUser < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :api_token, :string
    add_column :users, :api_token_temp, :string
    add_column :users, :apple_user_id, :string
  end
end
