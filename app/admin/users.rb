ActiveAdmin.register User do

  batch_action :destroy, false
  batch_action :disable do |ids|
    batch_action_collection.find(ids).each do |user|
      user.disable!
    end
    redirect_to collection_path, alert: "The users have been disabled."
  end

  batch_action :enable do |ids|
    batch_action_collection.find(ids).each do |user|
      user.enable!
    end
    redirect_to collection_path, alert: "The users have been enabled."
  end

  form do |f|
    f.inputs do
      f.input :email
      f.input :first_name
      f.input :last_name
      f.input :industry
      f.input :phone_number
      f.input :disabled
    end
    f.actions
  end

  index do
    selectable_column
    id_column
    column :email
    column :first_name
    column :last_name
    column :phone_number
    column :disabled
    column :current_sign_in_ip
    column :sign_in_count
    column :created_at
    actions
  end

  filter :email
  filter :first_name
  filter :last_name
  filter :disabled
  filter :phone_number
  filter :created_at
  filter :country

  show do
    attributes_table do
      row :email
      row :first_name
      row :last_name
      row :phone_number
      row :industry
      row :country
      row :disabled
      row :sign_in_count
      row :current_sign_in_at
      row :last_sign_in_at
      row :current_sign_in_ip
      row :last_sign_in_ip
      row :created_at
      row :updated_at
    end
  end
end
