class MembershipsController < ApplicationController
  layout "minimal"
  before_action :set_space

  def new
    @user = User.new
  end

  def create
    @user = User.create!(user_params)
    @membership = @space.memberships.create!(user: @user)

    redirect_to space_posts_path(@space.slug), notice: "Successfully joined the space!"
  end

  private

  def set_space
    @space = Space.find_by!(join_code: params[:join_code])
  end

  def user_params
    params.require(:user).permit(:name, :email)
  end
end
