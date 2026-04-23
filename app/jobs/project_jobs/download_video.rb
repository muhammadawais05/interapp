module ProjectJobs
  class DownloadVideo
    include Sidekiq::Worker
    sidekiq_options queue: 'project', retry: 3
    require 'tmpdir'

    def perform project_id
      @project = Project.find_by id: project_id
      return unless @project.present? and @project.video_link.present? and !@project.video_link.empty?

      if @project.video_retry_count > 3
        @project.update(status: "failed") if @project.public_video_url.nil? or @project.public_video_url.empty?

      else
        logger.info "------------Updating URL-------------"
        logger.info "Downloading Video for #{@project.id}"
        logger.info "-------------------------------------"
        Dir.mktmpdir do |dir|
          system "youtube-dl -f mp4 -o '#{dir}/video.%(ext)s' #{@project.video_link}"

          time_in_seconds = Time.now + 20.seconds
          while !File.exists?("#{dir}/video.mp4") and Time.now < time_in_seconds
          end

          logger.info "------------Updating URL-------------"
          logger.info "Increasing Count for #{@project.id}"
          logger.info "-------------------------------------"

          @project.update(video_retry_count: @project.video_retry_count + 1)
          file_url = upload_file dir
          update_project file_url
        end
      end
    end

    private
    def download_from_s3 filename
      File.open(filename, "w") do |file|
        file.binmode
        HTTParty.get(@project.video_path, stream_body: true) do |fragment|
          file.write(fragment)
        end
      end
    end

    def update_project url
      logger.info "------------Updating URL-------------"
      logger.info url.inspect
      logger.info "-------------------------------------"
      return if url.nil? or url.empty?

      @project.update(public_video_url: url)
    end

    def upload_file dir
      object = get_s3_object
      object.upload_file("#{dir}/video.mp4", acl: "public-read", content_type: "video/mp4")
      object.public_url
    end

    def get_object_key
      "#{@project.name.gsub(/\s+/, "")}-#{Date.today.to_s}.mp4"
    end

    def get_s3_object
      Aws::S3::Resource.new(
        access_key_id: ENV['AWS_ACCESS_KEY_ID'],
        secret_access_key: ENV['AWS_SECRET_ACESS_KEY'],
        region: ENV['AWS_REGION']).bucket(ENV['AWS_BUCKET']
      ).object(get_object_key)
    end
  end
end
