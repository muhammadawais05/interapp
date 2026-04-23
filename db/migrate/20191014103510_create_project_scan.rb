class CreateProjectScan < ActiveRecord::Migration[5.2]
  def change
    create_table :project_scans do |t|
      t.references :project, foregin_key: true
      t.integer :current_package, default: 0
      t.integer :amount

      t.timestamps null: false
    end
  end
end
