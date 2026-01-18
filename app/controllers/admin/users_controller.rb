class Admin::UsersController < AdminController
  before_action :set_user, only: %i[ destroy ]

  def index
    @users = User.all.order(name: :asc)
  end

  def destroy
    @user.destroy!

    respond_to do |format|
      format.html { redirect_to admin_users_path, notice: "User was successfully destroyed.", status: :see_other }
    end
  end

  private

  def set_user
    @user = User.find(params.expect(:id))
  end
end
