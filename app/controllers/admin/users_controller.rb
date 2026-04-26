class Admin::UsersController < AdminController
  before_action :set_user, only: %i[ edit update destroy ]
  before_action :set_circle, only: :index

  def index
    @users = (@circle ? @circle.users : User.all).order(name: :asc)
  end

  def edit
  end

  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to admin_users_path, notice: "User was successfully updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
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

  def set_circle
    @circle = Circle.find(params[:circle_id]) if params[:circle_id].present?
  end

  def user_params
    params.expect(user: [ { circle_ids: [] } ])
  end
end
