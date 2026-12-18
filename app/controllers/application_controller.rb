class ApplicationController < ActionController::Base
  helper_method :current_user

  private

  # Demo only. A real app would authenticate here (SSO, for example).
  def current_user
    @current_user ||= User.find_by(id: session[:demo_user_id]) || User.order(:id).first!
  end
end
