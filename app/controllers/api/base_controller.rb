module Api
  class BaseController < ApplicationController
    skip_forgery_protection
    skip_before_action :require_login
    before_action :require_api_login

    rescue_from ActiveRecord::RecordNotFound do
      render json: { error: "Record not found" }, status: :not_found
    end

    rescue_from ActionController::ParameterMissing do |e|
      render json: { error: "Missing parameter: #{e.param}" }, status: :bad_request
    end

    private

    def current_user
      @current_user ||= super || basic_auth_user
    end

    def basic_auth_user
      authenticate_with_http_basic do |email, password|
        user = User.find_by(email: email.to_s.strip.downcase)
        user if user&.authenticate(password)
      end
    end

    def require_api_login
      render json: { error: "Authentication required" }, status: :unauthorized unless current_user
    end

    def require_api_instructor
      render json: { error: "Instructor access required" }, status: :forbidden unless current_user.instructor?
    end
  end
end
