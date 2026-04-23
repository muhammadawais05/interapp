class Subscription < ApplicationRecord
  belongs_to :user, optional: true
  after_update :pause_all_projects

  private

  def pause_all_projects
    if self.saved_change_to_attribute?(:active) && !active
      self.user.projects.update_all(status: 'paused')
      ProjectJobs::DeactivateAllTargets.perform_in(1.second, self.user_id)
    end
  end
end