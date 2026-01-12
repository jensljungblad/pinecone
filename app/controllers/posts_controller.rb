class PostsController < ApplicationController
  before_action :set_space

  def index
    @posts = @space.posts.published.order(created_at: :desc)
  end

  private

  def set_space
    @space = Space.find_by!(slug: params[:space_slug])
  end
end
