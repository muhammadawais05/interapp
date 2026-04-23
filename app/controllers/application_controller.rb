require "application_responder"

class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  protect_from_forgery unless: -> { request.format.json? }
  self.responder = ApplicationResponder
  respond_to :html

  private
    def after_sign_out_path_for(resource_or_scope)
      new_user_session_path
    end
end
