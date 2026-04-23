ActiveAdmin.register Project, as: "Campaign" do
  batch_action :destroy, false
  actions :all, :except => [:edit, :show, :new]

  batch_action :pause do |ids|
    batch_action_collection.find(ids).each do |user|
      user.pause!
    end
    redirect_to collection_path, alert: "The campaigns have been paused."
  end

  batch_action :activate do |ids|
    batch_action_collection.find(ids).each do |user|
      user.activate!
    end
    redirect_to collection_path, alert: "The campaigns have been activated."
  end

  index do
    selectable_column
    id_column
    column :name
    column :status
    column :public_video_url
    column :created_at
    column :updated_at
    actions
  end
end
