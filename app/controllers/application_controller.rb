class ApplicationController < ActionController::Base
  before_action :require_login
  helper_method :current_user, :logged_in?, :home_path_for

  rescue_from ActiveRecord::RecordNotFound do
    redirect_to(logged_in? ? home_path_for(current_user) : welcome_path,
                alert: "The page or record you asked for could not be found.")
  end

  rescue_from ActionController::ParameterMissing do
    redirect_back fallback_location: welcome_path, alert: "The form was incomplete. Please try again."
  end

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def home_path_for(user)
    user.instructor? ? instructor_root_path : student_root_path
  end

  def require_login
    return if logged_in?
    redirect_to login_path, alert: "Please log in to continue."
  end

  def require_instructor
    return if current_user&.instructor?
    redirect_to(logged_in? ? home_path_for(current_user) : login_path,
                alert: "You do not have access to that page.")
  end

  def require_student
    return if current_user&.student?
    redirect_to(logged_in? ? home_path_for(current_user) : login_path,
                alert: "You do not have access to that page.")
  end
end
