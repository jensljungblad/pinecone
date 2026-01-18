class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_space
  helper_method :current_user

  private

  def current_space
    @space ||= Space.find_by!(slug: params[:space_slug]) if params[:space_slug]
  end

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def require_authentication
    redirect_to new_session_path, alert: "Please sign in first" unless current_user
  end

  def require_space_authentication
    return if current_space.public? || (current_user && current_user.spaces.include?(current_space))

    if current_user
      redirect_to spaces_path, alert: "You do not have access to this space"
    else
      redirect_to new_session_path, alert: "Please sign in first"
    end
  end
end
