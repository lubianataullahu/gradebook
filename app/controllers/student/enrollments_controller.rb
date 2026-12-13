module Student
  class EnrollmentsController < BaseController
    def show
      @enrollment = current_user.enrollments.includes(:grades, course: :assessment_items).find(params[:id])
      @grades = @enrollment.grades.index_by(&:assessment_item_id)
    end
  end
end
