class DemoSessionsController < ApplicationController
  def create
    session[:demo_user_id] = User.find(params.expect(:user_id)).id
    redirect_to root_path
  end
end
