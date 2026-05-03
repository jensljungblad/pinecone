class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :require_account_setup

  helper_method :current_user, :current_account

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def current_account
    @current_account ||= Account.first
  end

  def require_authentication
    redirect_to new_session_path, alert: "Please sign in first" unless current_user
  end

  def require_account_setup
    redirect_to setup_path unless Account.any?
  end
end
