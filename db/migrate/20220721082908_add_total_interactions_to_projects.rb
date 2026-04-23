class AddTotalInteractionsToProjects < ActiveRecord::Migration[5.2]
  def change
    add_column :projects, :total_interactions, :integer, default: 0
  end
end
