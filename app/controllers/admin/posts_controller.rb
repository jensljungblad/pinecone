class Admin::PostsController < AdminController
  before_action :set_post, only: %i[ edit update destroy ]
  before_action :set_circle, only: :index

  def index
    @posts = (@circle ? @circle.posts : Post.all).order(created_at: :desc)
  end

  def new
    @post = Post.new
  end

  def edit
  end

  def create
    @post = Post.new(post_params)

    respond_to do |format|
      if @post.save
        format.html { redirect_to admin_posts_path, notice: "Post was successfully created." }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @post.update(post_params)
        format.html { redirect_to admin_posts_path, notice: "Post was successfully updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @post.destroy!

    respond_to do |format|
      format.html { redirect_to admin_posts_path, notice: "Post was successfully destroyed.", status: :see_other }
    end
  end

  private

  def set_post
    @post = Post.find(params.expect(:id))
  end

  def set_circle
    @circle = Circle.find(params[:circle_id]) if params[:circle_id].present?
  end

  def post_params
    params.expect(post: [ :message, :published, { circle_ids: [], attachments_attributes: [ [ :id, :file, :_destroy ] ] } ])
  end
end
