class WelcomeController < ApplicationController
  skip_before_action :require_login

  def index
    @semesters = Semester.last(5, Course.distinct.pluck(:semester)).reverse
    @courses = Course.where(semester: @semesters).includes(:enrollments)
                     .sort_by { |c| [-Semester.rank(c.semester), c.code] }
  end

  def statistics
    course = Course.find_by(id: params[:id])
    return render json: { error: "Course not found" }, status: :not_found unless course
    render json: course.grade_statistics
  end
end
