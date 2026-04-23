class CreateProject < ActiveRecord::Migration[5.2]
  def change
    create_table :projects do |t|
      t.string :name
      t.string :video_link
      t.string :target_id
      t.string :gif_link
      t.string :fb_link
      t.string :insta_link
      t.string :web_link
      t.references :user, index: true

      t.timestamps null: false
    end
  end
end
