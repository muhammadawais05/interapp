class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new

    can :manage, Project, user_id: user.id
    can :manage, User, id: user.id
    can :manage, Payment, id: user.id
  end
end
