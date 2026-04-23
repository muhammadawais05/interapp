module Interactions
  class FixVideos

    def perform
      Project
        .where
        .not(video_link: "")
        .where(public_video_url: "", status: "processing")
        .where("video_retry_count < 3")
        .find_each do |project|
          ProjectJobs::DownloadVideoJob.perform_in(1.second, project.id)
      end

      Project.where.not(video_link: "").where(public_video_url: "", video_retry_count: 0, status: "active").find_each do |project|
        project.update(status: "processing")
        ProjectJobs::DownloadVideoJob.perform_in(1.second, project.id)
      end

      Project.where("video_retry_count >= 3").update_all(status: "failed")
    end
  end
end
