class Admin::UsersController < AdminController
  def index
    @users = User.where(admin: false).order(:name)
  end

  # Removing someone deletes their account, which also signs them out.
  def destroy
    user = User.where(admin: false).find(params.expect(:id))
    user.destroy!
    redirect_to admin_users_path, notice: "#{user.name} was removed.", status: :see_other
  end
end
