class AddSelectedMediaToProject < ActiveRecord::Migration[5.2]
  def change
    add_column :projects, :selected_media, :integer
  end
end
