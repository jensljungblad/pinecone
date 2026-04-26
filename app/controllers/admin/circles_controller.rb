class Admin::CirclesController < AdminController
  before_action :set_circle, only: %i[ edit update destroy ]

  def index
    @circles = Circle.all.order(created_at: :asc)
  end

  def new
    @circle = Circle.new
  end

  def edit
  end

  def create
    @circle = Circle.new(circle_params)

    respond_to do |format|
      if @circle.save
        format.html { redirect_to admin_circles_path, notice: "Circle was successfully created." }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @circle.update(circle_params)
        format.html { redirect_to admin_circles_path, notice: "Circle was successfully updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @circle.destroy!

    respond_to do |format|
      format.html { redirect_to admin_circles_path, notice: "Circle was successfully destroyed.", status: :see_other }
    end
  end

  private

  def set_circle
    @circle = Circle.find(params.expect(:id))
  end

  def circle_params
    params.expect(circle: [ :name ])
  end
end
