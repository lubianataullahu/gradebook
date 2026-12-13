module Instructor
  class StudentsController < BaseController
    include StudentParams
    before_action :set_student, only: %i[show edit update destroy]

    def index
      @students = User.student.order(:surname, :name)
    end

    def show
      @enrollments = @student.enrollments.includes(:grades, course: :assessment_items)
    end

    def new
      @student = User.new
    end

    def create
      @student = User.new(student_params.merge(role: :student))
      if @student.save
        redirect_to instructor_students_path, notice: "Student created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @student.update(student_params)
        redirect_to instructor_students_path, notice: "Student updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @student.destroy
      redirect_to instructor_students_path, notice: "Student deleted."
    end

    private

    def set_student
      @student = User.student.find(params[:id])
    end
  end
end
