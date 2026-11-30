class JoinController < ApplicationController
  layout "minimal"
  before_action :set_account

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      session[:user_id] = @user.id
      redirect_to posts_path, notice: "Welcome!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_account
    @account = Account.find_by!(join_code: params[:join_code])
  end

  def user_params
    params.require(:user).permit(:username, :password, :name)
  end
end
