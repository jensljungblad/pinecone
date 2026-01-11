class Admin::SpacesController < AdminController
  before_action :set_space, only: %i[ edit update destroy ]

  def index
    @spaces = Space.all.order(created_at: :asc)
  end

  def new
    @space = Space.new
  end

  def edit
  end

  def create
    @space = Space.new(space_params)

    respond_to do |format|
      if @space.save
        format.html { redirect_to admin_spaces_path, notice: "Space was successfully created." }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @space.update(space_params)
        format.html { redirect_to admin_spaces_path, notice: "Space was successfully updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @space.destroy!

    respond_to do |format|
      format.html { redirect_to admin_spaces_path, notice: "Space was successfully destroyed.", status: :see_other }
    end
  end

  private

  def set_space
    @space = Space.find(params.expect(:id))
  end

  def space_params
    params.expect(space: [ :name, :slug, :public ])
  end
end
