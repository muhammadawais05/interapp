class AddCreateParamsToProject < ActiveRecord::Migration[5.2]
  def change
    add_column :projects, :orientation, :integer
    add_column :projects, :template, :integer
  end
end
