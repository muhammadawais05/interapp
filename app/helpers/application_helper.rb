module ApplicationHelper
  def valid_trail(current_user)
    if current_user.previous_package == "package_4"
      DateTime.now < (current_user.created_at + 1.minute)
    else
      DateTime.now < (current_user.created_at + 15.days)
    end
  end

  def auto_pause(current_user)
    current_user.projects.update_all(status: 'paused')
    ProjectJobs::DeactivateAllTargets.perform_in(1.second, current_user.id)
  end 

  def valid_campaign?(current_user)
    @current_package = current_user.package
    case @current_package
      when "package_3"
        return current_user.account_limit_available?
      when "package_2"
        return  current_user.account_limit_available? 
      when "package_1"
        return  current_user.account_limit_available? 
      when "package_4"
        return current_user.account_limit_available?
    end
  end 

  def trial_days_left
    if current_user.current_period_end
      (current_user.current_period_end - Date.today).to_i > 0 ? (current_user.current_period_end - Date.today).to_i : 0
    end
  end
end
