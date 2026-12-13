module Api
  class GradesController < BaseController
    before_action :require_api_instructor

    def create
      raw = params.require(:grades)
      return render json: { error: "grades must be a list" }, status: :bad_request unless raw.is_a?(Array)

      entries = raw.map do |g|
        g.permit(:student_id, :course_code, :semester, :assessment_title, :grade)
      end

      submission = GradeSubmission.new(entries)
      if submission.call
        render json: { submitted: submission.grades.size }, status: :created
      else
        render json: { errors: submission.errors }, status: :unprocessable_entity
      end
    end
  end
end
