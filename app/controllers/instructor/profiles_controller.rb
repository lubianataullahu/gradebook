module Instructor
  class ProfilesController < BaseController
    def edit
      @user = User.find(current_user.id)
    end

    def update
      @user = User.find(current_user.id)
      if @user.update(profile_params)
        redirect_to instructor_root_path, notice: "Personal info updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def profile_params
      params.require(:user).permit(:name, :surname, :email, :password, :password_confirmation)
    end
  end
end
