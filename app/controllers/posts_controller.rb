class PostsController < ApplicationController
  before_action :require_authentication

  def index
    @posts = Post.newest_first.includes(:comments, reactions: :user, attachments: { file_attachment: :blob })
  end

  def show
    @post = Post.includes(reactions: :user, comments: :user, attachments: { file_attachment: :blob }).find(params[:id])
  end
end
