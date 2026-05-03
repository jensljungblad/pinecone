class JoinController < ApplicationController
  layout "minimal"
  before_action :set_account

  def new
    @user = User.new
  end

  def create
    @user = User.create!(user_params)
    session[:user_id] = @user.id

    redirect_to posts_path, notice: "Welcome!"
  end

  private

  def set_account
    @account = Account.find_by!(join_code: params[:join_code])
  end

  def user_params
    params.require(:user).permit(:username, :password, :name)
  end
end
