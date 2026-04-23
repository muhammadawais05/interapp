module ProjectJobs
  class DeleteTarget
    include Sidekiq::Worker
    sidekiq_options queue: 'project', retry: 3

    def perform target_id
      vws = ::Integrations::Vuforia.new
      
      vws.deativate_target_by_id target_id
      sleep 5
      vws.delete_target_by_id target_id
    end
  end
end
