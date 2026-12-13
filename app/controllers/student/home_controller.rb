module Student
  class HomeController < BaseController
    def show
      @enrollments = current_user.enrollments.includes(:grades, course: :assessment_items)
                                 .sort_by { |e| -Semester.rank(e.course.semester) }
    end
  end
end
