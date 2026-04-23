class CreateIntegrationLogs < ActiveRecord::Migration[5.2]
  def change
    create_table :integration_logs do |t|
      t.references :loggable, index: true, polymorphic: true
      t.string :request
      t.string :response
      t.string :api_name
      t.string :action

      t.timestamps null: false
    end
  end
end
