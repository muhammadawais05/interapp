class CreatePromotion < ActiveRecord::Migration[5.2]
  def change
    create_table :promotions do |t|
      t.string :code
      t.decimal :amount, precision: 64, scale: 12, default: 0

      t.timestamps null: false
    end
  end
end
