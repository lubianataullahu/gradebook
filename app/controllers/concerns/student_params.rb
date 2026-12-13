module StudentParams
  private

  def student_params
    params.require(:user).permit(:name, :surname, :email, :password, :password_confirmation)
  end
end
