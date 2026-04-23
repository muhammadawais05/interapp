class AddColumnToUser < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :current_period_start, :date
  end
end
