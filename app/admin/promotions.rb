ActiveAdmin.register Promotion do
  permit_params :code, :amount, :free_scans

  index do
    selectable_column
    id_column
    column :code
    column :amount
    column :created_at
    actions
  end

  filter :code
  filter :created_at

  form do |f|
    f.inputs do
      f.input :code, new_record: 'Leave Comment'
      f.input :amount
      f.input :free_scans
    end
    f.actions
  end

  show do
    attributes_table do
      row :code
      row :amount
      row :free_scans
      row :created_at
      row :updated_at
    end
  end
end
