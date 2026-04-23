class CreateUserPromotions < ActiveRecord::Migration[5.2]
  def change
    create_table :user_promotions do |t|
      t.references :user, foregin_key: true
      t.references :promotion, foregin_key: true

      t.timestamps null: false
    end
    add_column :promotions, :free_scans, :integer, default: 0
  end
end
