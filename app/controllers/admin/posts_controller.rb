class Admin::PostsController < AdminController
  before_action :set_post, only: %i[ edit update destroy ]
  before_action :set_space, only: %i[ index new ]

  def index
    @posts = @space.posts.order(created_at: :desc)
  end

  def new
    @post = Post.new(space: @space)
  end

  def edit
  end

  def create
    @post = Post.new(post_params)

    respond_to do |format|
      if @post.save
        format.html { redirect_to admin_posts_path(space_id: @post.space_id), notice: "Post was successfully created." }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @post.update(post_params)
        format.html { redirect_to admin_posts_path(space_id: @post.space_id), notice: "Post was successfully updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @post.destroy!

    respond_to do |format|
      format.html { redirect_to admin_posts_path(space_id: @post.space_id), notice: "Post was successfully destroyed.", status: :see_other }
    end
  end

  private

  def set_post
    @post = Post.find(params.expect(:id))
  end

  def set_space
    if params[:space_id].present?
      @space = Space.find(params[:space_id])
    else
      @space = Space.first
    end
  end

  def post_params
    params.expect(post: [ :message, :published, :space_id, { attachments_attributes: [ [ :id, :file, :_destroy ] ] } ])
  end
end
