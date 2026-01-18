class SessionsController < ApplicationController
  layout "minimal"
  before_action :redirect_if_authenticated, only: [ :new, :create ]

  def new
    @user = User.new
  end

  def create
    if params[:credential]
      authenticate_with_passkey
    else
      authenticate_with_password
    end
  end

  def destroy
    session[:user_id] = nil
    redirect_to new_session_path, notice: "Signed out successfully"
  end

  private

  def authenticate_with_password
    user = User.find_by(username: params[:session][:username])

    if user&.authenticate(params[:session][:password])
      session[:user_id] = user.id
      redirect_to spaces_path, notice: "Signed in successfully"
    else
      flash.now[:alert] = "Invalid username or password"
      @user = User.new(username: params[:session][:username]) # TODO: why set @user here and not above?
      render :new, status: :unprocessable_entity
    end
  end

  def authenticate_with_passkey
    flash[:alert] = "Passkey authentication not yet implemented"
    render :new, status: :unprocessable_entity
  end

  def redirect_if_authenticated
    redirect_to spaces_path, notice: "You're already signed in" if current_user
  end
end
