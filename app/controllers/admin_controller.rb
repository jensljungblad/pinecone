class AdminController < ApplicationController
  layout "admin"

  before_action :require_authentication
  before_action :require_admin

  private

  def require_admin
    redirect_to posts_path, alert: "You do not have access to admin." unless current_user&.admin?
  end
end
