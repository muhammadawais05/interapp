class ChangeColumn < ActiveRecord::Migration[5.2]
  def change
    change_table :project_scans do |t|
      t.change :amount, :float
    end
  end
end
