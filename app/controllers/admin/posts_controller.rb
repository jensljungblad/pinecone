class Admin::PostsController < AdminController
  before_action :set_post, only: %i[ show edit update destroy ]

  def index
    # # Allow viewing a subset of posts in the admin index: public (published) or private (drafts).
    # # Default to showing public items so the admin can quickly preview published posts.
    # @visibility = params[:visibility].presence || "public"

    # @posts = case @visibility
    # when "private"
    #   Post.where(published: false).order(created_at: :desc)
    # when "public"
    #   Post.where(published: true).order(created_at: :desc)
    # else
    #   Post.all.order(created_at: :desc)
    # end

    @posts = Post.all.order(created_at: :desc)
  end

  def show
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
        format.html { redirect_to [ :admin, @post ], notice: "Post was successfully created." }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @post.update(post_params)
        format.html { redirect_to [ :admin, @post ], notice: "Post was successfully updated.", status: :see_other }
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

  # Use callbacks to share common setup or constraints between actions.
  def set_post
    @post = Post.find(params.expect(:id))
  end

  # Only allow a list of trusted parameters through.
  def post_params
    params.expect(post: [ :message, :published, :space_id, { attachments_attributes: [ [ :id, :file, :_destroy ] ] } ])
  end
end
