class CreateCustomLinks < ActiveRecord::Migration[5.2]
  def change
    create_table :custom_links do |t|
      t.string :link
      t.references :project, foreign_key: true

      t.timestamps null: false
    end

    remove_column :projects, :custom_links, :string, array: true, default: []
  end
end
