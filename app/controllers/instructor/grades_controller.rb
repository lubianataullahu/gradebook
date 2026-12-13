module Instructor
  class GradesController < BaseController
    before_action :set_context
    before_action :set_grade, only: %i[edit update destroy]

    def index
      @grades = @enrollment.grades.includes(:assessment_item)
    end

    def new
      @grade = @enrollment.grades.new
      load_available_items
    end

    def create
      @grade = @enrollment.grades.new(params.require(:grade).permit(:assessment_item_id, :value))
      if @grade.save
        redirect_to grades_index_path, notice: "Grade added."
      else
        load_available_items
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @grade.update(params.require(:grade).permit(:value))
        redirect_to grades_index_path, notice: "Grade updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @grade.destroy
      redirect_to grades_index_path, notice: "Grade deleted."
    end

    private

    def set_context
      @course = Course.find(params[:course_id])
      @enrollment = @course.enrollments.find(params[:enrollment_id])
    end

    def set_grade
      @grade = @enrollment.grades.find(params[:id])
    end

    def load_available_items
      @available_items = @course.assessment_items
                                .where.not(id: @enrollment.grades.select(:assessment_item_id))
    end

    def grades_index_path
      instructor_course_enrollment_grades_path(@course, @enrollment)
    end
  end
end
