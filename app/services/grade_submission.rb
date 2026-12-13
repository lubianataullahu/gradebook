class GradeSubmission
  attr_reader :errors, :grades

  def initialize(entries)
    @entries = entries
    @errors = []
    @grades = []
  end

  # All or nothing: returns true only when every entry is valid and saved.
  def call
    @entries.each_with_index { |entry, index| prepare(entry, index) }
    return false if @errors.any?

    Grade.transaction { @grades.each(&:save!) }
    true
  rescue ActiveRecord::RecordInvalid => e
    add_error(nil, e.message)
    false
  end

  private

  def prepare(entry, index)
    student = User.student.find_by(id: entry[:student_id])
    return add_error(index, "Student not found") unless student

    course = Course.find_by(code: entry[:course_code], semester: entry[:semester])
    return add_error(index, "Course not found for that code and semester") unless course

    enrollment = Enrollment.find_by(user: student, course: course)
    return add_error(index, "Student is not registered in this course") unless enrollment

    item = course.assessment_items.find_by(title: entry[:assessment_title])
    return add_error(index, "Assessment item not found in this course") unless item

    grade = Grade.find_or_initialize_by(enrollment: enrollment, assessment_item: item)
    grade.value = entry[:grade]
    if grade.valid?
      @grades << grade
    else
      add_error(index, *grade.errors.full_messages)
    end
  end

  def add_error(index, *messages)
    @errors << { index: index, errors: messages }
  end
end
