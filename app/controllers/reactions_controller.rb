class ReactionsController < ApplicationController
  before_action :require_authentication
  before_action :require_reactions_enabled
  before_action :set_post

  def create
    @post.reactions.find_or_create_by!(user: current_user)
    redirect_back_or_to posts_path, status: :see_other
  end

  def destroy
    @post.reactions.where(user: current_user).destroy_all
    redirect_back_or_to posts_path, status: :see_other
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end

  def require_reactions_enabled
    redirect_to posts_path, alert: "Reactions are disabled." unless current_account.enable_reactions
  end
end
