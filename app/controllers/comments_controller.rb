class CommentsController < ApplicationController
  before_action :require_authentication
  before_action :require_comments_enabled, only: :create
  before_action :set_post

  def create
    # Not built through @post.comments, so a failed comment isn't listed on the page.
    @comment = Comment.new(comment_params.merge(user: current_user, commentable: @post))

    if @comment.save
      redirect_to post_path(@post, anchor: helpers.dom_id(@comment)), status: :see_other
    else
      render "posts/show", status: :unprocessable_entity
    end
  end

  def destroy
    @comment = @post.comments.find(params[:id])
    @comment.destroy! if can_destroy?(@comment)
    redirect_to post_path(@post), status: :see_other
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end

  def can_destroy?(comment)
    comment.user == current_user || current_user.admin?
  end

  def require_comments_enabled
    redirect_to posts_path, alert: "Comments are disabled." unless current_account.enable_comments
  end

  def comment_params
    params.expect(comment: [ :body ])
  end
end
