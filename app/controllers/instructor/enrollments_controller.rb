module Instructor
  class EnrollmentsController < BaseController
    before_action :set_course

    def index
      @enrollments = @course.enrollments.includes(:user, :grades)
                            .sort_by { |e| [e.user.surname, e.user.name] }
    end

    def new
      @enrollment = @course.enrollments.new
      load_available_students
    end

    def create
      @enrollment = @course.enrollments.new(params.require(:enrollment).permit(:user_id))
      if @enrollment.save
        redirect_to instructor_course_enrollments_path(@course), notice: "Student added to the course."
      else
        load_available_students
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      @course.enrollments.find(params[:id]).destroy
      redirect_to instructor_course_enrollments_path(@course), notice: "Student removed from the course."
    end

    private

    def set_course
      @course = Course.find(params[:course_id])
    end

    def load_available_students
      @available_students = User.student
                                .where.not(id: @course.enrollments.select(:user_id))
                                .order(:surname, :name)
    end
  end
end
