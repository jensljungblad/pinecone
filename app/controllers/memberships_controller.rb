class MembershipsController < ApplicationController
  layout "minimal"
  before_action :set_circle

  def new
    @user = User.new
  end

  def create
    @user = User.create!(user_params)
    @membership = @circle.memberships.create!(user: @user)
    session[:user_id] = @user.id

    redirect_to posts_path, notice: "Successfully joined #{@circle.name}!"
  end

  private

  def set_circle
    @circle = Circle.find_by!(join_code: params[:join_code])
  end

  def user_params
    params.require(:user).permit(:username, :password, :name)
  end
end
