class CreatePayment < ActiveRecord::Migration[5.2]
  def change
    create_table :payments do |t|
      t.integer :amount
      t.json :response
      t.references :user, index: true, foreign_key: true

      t.timestamps null: false
    end

    add_column :users, :balance, :integer, default: 0
    add_column :users, :package, :integer, default: 0
  end
end
