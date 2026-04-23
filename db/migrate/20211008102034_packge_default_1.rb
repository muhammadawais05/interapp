class PackgeDefault1 < ActiveRecord::Migration[5.2]
  def change
    remove_column :users, :package
    add_column :users, :package, :integer, default: 1
  end
end
