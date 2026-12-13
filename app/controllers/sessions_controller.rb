class SessionsController < ApplicationController
  skip_before_action :require_login

  def new
    redirect_to home_path_for(current_user) if logged_in?
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      reset_session
      session[:user_id] = user.id
      redirect_to home_path_for(user)
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to welcome_path, notice: "You have been logged out."
  end
end
