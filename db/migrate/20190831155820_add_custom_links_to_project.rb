class AddCustomLinksToProject < ActiveRecord::Migration[5.2]
  def change
    add_column :projects, :custom_links, :string, array: true, default: []
  end
end
