class Project < ApplicationRecord
  include Loggable
  include Rails.application.routes.url_helpers
  attr_accessor :video

  scope :target_projects, -> { where.not(target_id: nil, status: "archived") }
  attribute :remove_attachments

  has_one_attached :audio, dependent: :destroy
  has_one_attached :image, dependent: :destroy
  has_many_attached :gallery_images, dependent: :destroy
  belongs_to :user
  has_many :custom_links, dependent: :destroy
  has_many :project_scans, dependent: :nullify

  enum status: { active: 0, paused: 1, archived: 2, processing: 3, failed: 4 }
  enum orientation: { landscape: 0, portrait: 1 }
  enum template: { option_1: 0, option_2: 1 }
  enum selected_links: { social: 0, custom: 1 }
  enum selected_media: { video_media: 0, giphy_media: 1 }

  validate :add_target

  after_create :intialize_project
  after_update :update_meta, if: Proc.new { |p| p.public_video_url.present? and p.saved_change_to_public_video_url? }
  after_destroy :destroy_target

  accepts_nested_attributes_for :custom_links

  [:image].each do |attribute|
    define_method:"#{attribute}_path" do
      return "" if !self.send(attribute).attached?

      if Rails.env.development? || Rails.env.test?
        ActiveStorage::Blob.service.send(:path_for, self.send(attribute).key)
      else
        self.send(attribute).service_url
      end
    end

    define_method:"#{attribute}_amazon_path" do
      path = self.send("#{attribute.to_s}_path")
      tempfile = Tempfile.new([self.send(attribute).filename.base, self.send(attribute).filename.extension])
      tempfile.binmode
      tempfile.write HTTParty.get(path)
      tempfile.close
      tempfile.path
    end
  end

  def pause!
    update_column :status, 1
  end

  def activate!
    update_column :status, 0
  end

  def project_per_interaction_cost
    user.amount_per_experince * 0.01
  end

  def interactions_cost_calulation
    response = retrieve_individual_target_summary self.target_id
    if (response.present? && response["result_code"] == "Success")
      present_interactions_count = self.total_interactions
      pending_cost_calulation  response["total_recos"] / 5 , present_interactions_count
    else
      errors.add :base, "Record Not Found"
    end
  end

  def self.gallery_image_amazon_path(id)
    image = ActiveStorage::Attachment.find id
    path = image.service_url
    tempfile = Tempfile.new([image.filename.base, image.filename.extension])
    tempfile.binmode
    tempfile.write HTTParty.get(path)
    tempfile.close
    tempfile.path
  end

  def upload_video
    return unless video.present?

    object = get_s3_object
    object.upload_file(video.path, acl: "public-read", content_type: "video/mp4")
    self.public_video_url = object.public_url
  end

  def destroy_blank_custom_links
    self.custom_links.map { |item| item.destroy! if item.link.blank? }
    self.custom_links.build
  end

  private

  def destroy_target
    ProjectJobs::DeleteTarget.perform_async self.target_id
  end

  def intialize_project
    if video_link.present? and !video_link.empty?
      ::ProjectJobs::DownloadVideo.perform_in(1.second, id)
    else
      ::ProjectJobs::UpdateMeta.perform_in(30.seconds, id)
    end
  end

   def pending_cost_calulation grouped_reco , interactions_count
      pending_interactions_count = (grouped_reco ) - interactions_count
      pending_interactions_cost = (pending_interactions_count).floor() * (self.project_per_interaction_cost)
      if (pending_interactions_cost <= 0)
        errors.add :base, "No New Interactions"
      else
        valid_deduction? pending_interactions_cost, pending_interactions_count
      end
  end

  def valid_deduction? pending_cost, pending_count
    if ((pending_cost <= self.user.balance_dollar || ApplicationController.helpers.valid_trail(self.user)))
      self.user.deduct_user_balance(pending_cost * 100)  if !ApplicationController.helpers.valid_trail(self.user)
      Project.update_counters(self.id, :total_interactions => pending_count)
      return "Success"
    else
      errors.add :base, "Low Balance"
    end
  end

  def retrieve_individual_target_summary(target_id)
    client = Vws::Api.new(ENV["VU_ACCESS_KEY"], ENV["VU_SECRET_KEY"])
    summary = client.target_summary target_id
    summary && summary.length >= 2 ? JSON.parse(summary) : nil
  end

  def update_meta
    ::ProjectJobs::UpdateMeta.perform_in(30.seconds, id)
  end

  def add_target
    debugger
    return if id.present?

    upload_video if video.present?

    response = ::Integrations::Vuforia.new(self).add_target
    if response[:success]
      self.target_id = response[:result]
    else
      errors.add(:base, response[:result])
    end
  end


  def get_object_key
    "#{self.name.gsub(/\s+/, "")}-#{Date.today.to_s}.mp4"
  end

  def get_s3_object
    Aws::S3::Resource.new(
      access_key_id: ENV["AWS_ACCESS_KEY_ID"],
      secret_access_key: ENV["AWS_SECRET_ACESS_KEY"],
      region: ENV["AWS_REGION"],
    ).bucket(ENV["AWS_BUCKET"]).object(get_object_key)
  end
end
