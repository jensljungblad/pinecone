class PostsController < ApplicationController
  before_action :require_space_authentication

  def index
    @posts = current_space.posts.published.order(created_at: :desc)
  end
end
