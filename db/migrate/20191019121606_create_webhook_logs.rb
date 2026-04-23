class CreateWebhookLogs < ActiveRecord::Migration[5.2]
  def change
    create_table :webhook_logs do |t|
      t.string :wehbook_name
      t.string :params

      t.timestamps null: false
    end
  end
end
