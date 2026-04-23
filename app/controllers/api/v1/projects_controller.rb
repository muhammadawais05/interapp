class Api::V1::ProjectsController < Api::V1::ApiController
  before_action :set_host_url, only: [:get_image]
  skip_before_action :authenticate_token, only: [:get_image, :image_scan]

  def get_image
    send_file Project.gallery_image_amazon_path(params[:id])
  end

  def image_scan
    project = Project.find_by_id params[:id]
    if project
      if project.interactions_cost_calulation  == "Success"
        project.project_scans.create(
          current_package: project.user.package,
          amount: project.user.amount_per_experince
        )
        render json: { success: true, message: "Interaction Successful" }, status: 200

      else
        render json: { success: false, message: project.errors.full_messages.first }, status: 200
      end

    else
      render json: { success: false, message: "Invalid ID" }
    end
  end

  private

  def set_host_url
    ActiveStorage::Current.host = request.base_url
  end
end
