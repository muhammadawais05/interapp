module ProjectJobs
    class DeactivateAllTargets
      include Sidekiq::Worker
      sidekiq_options queue: 'project', retry: 3
  
      def perform userid
        projects = Project.select(:target_id,:id).where(user_id: userid)
        vws = ::Integrations::Vuforia.new

        projects.find_each do |project|
          vws.deativate_target_by_id project.target_id
        end
      end
    end
end