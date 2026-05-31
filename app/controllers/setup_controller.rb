class SetupController < ApplicationController
  layout "minimal"
  skip_before_action :require_account_setup
  before_action :prevent_if_account_exists

  def new
    @setup = Setup.new
  end

  def create
    @setup = Setup.new(setup_params)

    if @setup.save
      session[:user_id] = @setup.user.id
      redirect_to admin_root_path, notice: "Welcome to Pinecone!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def prevent_if_account_exists
    redirect_to root_path if Account.any?
  end

  def setup_params
    params.expect(setup: [ :username, :name, :password, :enable_comments, :enable_reactions ])
  end
end
