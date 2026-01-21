class SessionsController < ApplicationController
  layout "minimal"
  before_action :redirect_if_authenticated, only: [ :new, :create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Try again later." }

  def new
  end

  def create
    if user = User.authenticate_by(username: params[:username], password: params[:password])
      session[:user_id] = user.id
      redirect_to spaces_path, notice: "Signed in successfully"
    else
      redirect_to new_session_path, alert: "Invalid username or password"
    end
  end

  def destroy
    session[:user_id] = nil
    redirect_to new_session_path, notice: "Signed out successfully"
  end

  private

  def redirect_if_authenticated
    redirect_to spaces_path, notice: "You're already signed in" if current_user
  end
end
