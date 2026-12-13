module Api
  class StudentsController < BaseController
    include StudentParams
    before_action :require_api_instructor
    before_action :set_student, only: %i[show update destroy]

    def index
      render json: User.student.order(:surname, :name).map(&:as_api_json)
    end

    def show
      render json: @student.as_api_json
    end

    def create
      student = User.new(student_params.merge(role: :student))
      if student.save
        render json: student.as_api_json, status: :created
      else
        render json: { errors: student.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @student.update(student_params)
        render json: @student.as_api_json
      else
        render json: { errors: @student.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @student.destroy
      head :no_content
    end

    private

    def set_student
      @student = User.student.find(params[:id])
    end
  end
end
