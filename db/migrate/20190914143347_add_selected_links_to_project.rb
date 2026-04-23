class AddSelectedLinksToProject < ActiveRecord::Migration[5.2]
  def change
    add_column :projects, :selected_links, :integer
  end
end
