class AddColumnToSubscriptions < ActiveRecord::Migration[5.2]
  def change
    add_column :subscriptions, :days_left, :integer
  end
end
