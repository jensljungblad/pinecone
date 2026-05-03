class PostsController < ApplicationController
  before_action :require_authentication

  def index
    @posts = Post.visible_to(current_user).order(created_at: :desc)
  end

  def show
    @post = Post.visible_to(current_user).find(params[:id])
  end
end
