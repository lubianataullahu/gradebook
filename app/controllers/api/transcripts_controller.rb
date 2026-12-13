module Api
  class TranscriptsController < BaseController
    def show
      student = User.student.find(params[:student_id])

      unless current_user.instructor? || current_user.id == student.id
        return render json: { error: "You may only view your own transcript" }, status: :forbidden
      end

      [params[:start_semester], params[:end_semester]].each do |semester|
        next if semester.blank? || Semester.valid?(semester)
        return render json: { error: "Invalid semester '#{semester}'. Use a format like 'Fall 2026'" },
                      status: :unprocessable_entity
      end

      render json: Transcript.new(student,
                                  start_semester: params[:start_semester],
                                  end_semester: params[:end_semester])
    end
  end
end
