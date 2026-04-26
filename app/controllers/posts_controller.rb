class PostsController < ApplicationController
  before_action :require_authentication

  def index
    @posts = visible_posts.order(created_at: :desc)
  end

  def show
    @post = visible_posts.find(params[:id])
  end

  private

  def visible_posts
    Post.published
        .joins(:circles)
        .where(circles: { id: current_user.circle_ids })
        .distinct
  end
end
