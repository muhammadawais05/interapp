class CreateSubscription < ActiveRecord::Migration[5.2]
  def change
    create_table :subscriptions do |t|
      t.references :user
      t.string :subscription_id
      t.boolean :active
      t.float :amount
      t.string :plan_id
      t.string :time

      t.timestamps
    end
  end
end
