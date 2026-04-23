module ProjectJobs
  class UpdateMeta
    include Sidekiq::Worker
    sidekiq_options queue: 'project', retry: 3

    def perform project_id, retry_count=0
      @project = Project.find_by id: project_id
      return if @project.nil?

      if retry_count > 5
        @project.update(status: "failed")

      else
        response = Integrations::Vuforia.new(@project).update_target_metadata
        response = JSON.parse response

        if response["result_code"].nil? or response["result_code"] != "Success"
          ::ProjectJobs::UpdateMeta.perform_in(1.minutes, project_id, retry_count + 1)

        elsif @project.public_video_url.present?
          @project.update(status: "active")
        end
      end

    end
  end
end
