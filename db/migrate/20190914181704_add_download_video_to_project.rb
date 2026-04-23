class AddDownloadVideoToProject < ActiveRecord::Migration[5.2]
  def change
    add_column :projects, :video_retry_count, :integer, default: 0
    add_column :projects, :public_video_url, :string
  end
end
