class Transcript
  def initialize(student, start_semester: nil, end_semester: nil)
    @student = student
    @from = start_semester.presence && Semester.rank(start_semester)
    @to = end_semester.presence && Semester.rank(end_semester)
  end

  def as_json(*)
    {
      student: @student.as_api_json,
      semesters: grouped.map do |semester, enrollments|
        { semester: semester, courses: enrollments.map { |e| course_json(e) } }
      end
    }
  end

  private

  def grouped
    enrollments = @student.enrollments.includes(course: :assessment_items, grades: :assessment_item)
    enrollments = enrollments.select { |e| in_range?(Semester.rank(e.course.semester)) }
    enrollments.group_by { |e| e.course.semester }.sort_by { |semester, _| Semester.rank(semester) }
  end

  def in_range?(rank)
    (@from.nil? || rank >= @from) && (@to.nil? || rank <= @to)
  end

  def course_json(enrollment)
    course = enrollment.course
    {
      code: course.code,
      name: course.name,
      overall_grade: enrollment.overall_grade,
      grades: enrollment.grades.map do |g|
        { assessment: g.assessment_item.title, weight: g.assessment_item.weight, grade: g.value }
      end
    }
  end
end
