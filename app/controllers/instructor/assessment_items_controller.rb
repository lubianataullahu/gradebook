module Instructor
  class AssessmentItemsController < BaseController
    before_action :set_course
    before_action :set_item, only: %i[edit update destroy]

    def new
      @item = @course.assessment_items.new
    end

    def create
      @item = @course.assessment_items.new(item_params)
      if @item.save
        redirect_to instructor_course_path(@course), notice: "Assessment item added."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @item.update(item_params)
        redirect_to instructor_course_path(@course), notice: "Assessment item updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @item.destroy
      redirect_to instructor_course_path(@course), notice: "Assessment item deleted."
    end

    private

    def set_course
      @course = Course.find(params[:course_id])
    end

    def set_item
      @item = @course.assessment_items.find(params[:id])
    end

    def item_params
      params.require(:assessment_item).permit(:title, :weight)
    end
  end
end
