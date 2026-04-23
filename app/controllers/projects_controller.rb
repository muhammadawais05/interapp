class ProjectsController < ApplicationController
  include ApplicationHelper

  authorize_resource
  before_action :load_project, only: [:destroy, :update, :archive, :pause]
  before_action :account_restriction, only: [:index, :create, :update, :pause]

  def index
    @projects = @current_user.projects
      .target_projects
      .order(:name)

    if session[:subscription_id].present? && session[:customer_id].present? && session[:pre].present?
      @subscription_id = session[:subscription_id]
      @customer_id = session[:customer_id]
      @pre = session[:pre]
    end

    if session[:payment_success].present?
      flash[:success] = "Your payment has been processed and your monthly billing cycle will be every 30 days from today's date."
      @payment = current_user.payments.find session[:payment_success]
      @payment_charge = JSON.parse @payment.response
      session[:payment_success] = nil
    end

    respond_to do |format|
      format.html
      format.csv { send_data @projects.to_csv, filename: "projects-#{Date.today}.csv" }
    end
  end

  def create
    @project = @current_user.projects.new(create_params)
    if @project.save!
      image_path = (Rails.env.development? || Rails.env.test?) ? url_for(@project.image) : @project.image_path
      render json: { image_path: image_path }.to_json, adapter: :json
    else
      render json: { message: @project.errors }.to_json, status: :unprocessable_entity
    end
  end

  def new
    if !current_user.subscription
      @plan = true
    elsif is_low_balance
      @low_balance = true
    else
      @project = Project.new
      3.times { @project.custom_links.build }
    end
  end

  def edit
    @project = Project.find params[:id]
    3.times { @project.custom_links.build } if @project.custom_links && !is_custom_links_blank(@project.custom_links)
  end

  def update
    if @project.update(update_params)
      update_params[:remove_attachments].each do |id|
        next if id.nil? or id.empty?
        image = ActiveStorage::Attachment.find(id)
        image&.delete
      end
       check_connect_media
       @project.destroy_blank_custom_links
    end
    ::Integrations::Vuforia.new(@project).update_target
    render json: { success: true }.to_json, status: 200
  end

  def destroy
    if @project.status != "paused"
      @project.update(status: "paused")
    end

    @project.destroy!
    ::Integrations::Vuforia.new(@project).delete_target
    redirect_back(fallback_location: root_path)
  end

  def pause
    if ["paused"].include? @project.status
      if current_user.account_limit_available?
        @project.update(status: "active")
        redirect_to action: "index"
      else
        flash[:danger] = "Package active campaigns limit reached"
        redirect_to action: "index"
      end
    else
      @project.update(status: "paused")
      redirect_to action: "index"
    end
    ::Integrations::Vuforia.new(@project).deativate_target
  end

  def coming_soon
    @active_projects = @current_user.projects.where(status: "active").count
    @projects = @current_user.projects.order(:name)
    @allowed_campaigns = current_user.account_campaign_limit
  end

  def check_name
    project = Project.where.not(name: nil).find_by_name params[:name]
    render json: { exists: project.present? }, status: 200
  end

  private

  def is_custom_links_blank(custom_links)
    custom_links.any? { |item| item.link.blank? }
  end

  def check_connect_media
    if (params[:project][:selected_media] == "video_media" && params[:project][:video].present? && !@project.public_video_url.present?)
      @project.upload_video
      @project.update(gif_link: nil) if @project.public_video_url.present? && @project.selected_media == "video_media"
      ::Integrations::Vuforia.new(@project).update_target_metadata
    elsif (params[:project][:selected_media] == "giphy_media" && !params[:project][:video].present? && @project.public_video_url.present?)
      @project.update(gif_link: params[:project][:gif_link], public_video_url: nil)
      ::Integrations::Vuforia.new(@project).update_target_metadata
    elsif (params[:project][:selected_links] == 'custom'  && params[:project][:custom_links_attributes].present? )
      @project.update(fb_link:"", insta_link: "", web_link:"")
       ::Integrations::Vuforia.new(@project).update_target_metadata
    end
  end

  def account_restriction
    current_user.conditional_pause_all_projects
  end

  def load_project
    @project = @current_user.projects.find params[:id]
  end

  def is_low_balance
    (!valid_trail(current_user) && current_user.balance.to_f/100 < 10.0) || (current_user.package == "package_4" && current_user.balance.to_f/100 < 10.0)
  end

  def update_params
    params.require(:project).permit(
      :id,
      :name,
      :image,
      :video,
      :target_id,
      :video_link,
      :gif_link,
      :fb_link,
      :insta_link,
      :web_link,
      :orientation,
      :template,
      :selected_links,
      :selected_media,
      gallery_images: [],
      custom_links_attributes: [:id, :link, :icon],
      remove_attachments: [],
    )
  end

  def create_params
    params.require(:project).permit(
      :name,
      :image,
      :audio,
      :video,
      :target_id,
      :video_link,
      :gif_link,
      :fb_link,
      :insta_link,
      :web_link,
      :orientation,
      :template,
      :selected_links,
      :selected_media,
      gallery_images: [],
      custom_links_attributes: [:link, :icon],
    ).merge(user_id: @current_user.id, status: "active")
  end
end
