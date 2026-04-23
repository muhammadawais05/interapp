class CreateTransections < ActiveRecord::Migration[5.2]
  def change
    create_table :transections do |t|
      t.string :charge_id
      t.integer :amount_captured
      t.references :user, foreign_key: true

      t.timestamps
    end
  end
end
