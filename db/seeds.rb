return if User.exists?

PASSWORD = "Password123".freeze
rng = Random.new(2026)

[
  { name: "Elira", surname: "Hoxha", email: "instructor@uni.edu" },
  { name: "Arben", surname: "Leka", email: "instructor2@uni.edu" }
].each { |attrs| User.create!(attrs.merge(password: PASSWORD, role: :instructor)) }

student_names = [
  %w[Ana Dervishi], %w[Besnik Shehu], %w[Klara Gjoka], %w[Dritan Mema], %w[Enkela Prifti],
  %w[Fatjon Kola], %w[Gentiana Basha], %w[Hektor Noka], %w[Irena Cela], %w[Jon Hasa]
]

students = student_names.each_with_index.map do |(name, surname), i|
  User.create!(name: name, surname: surname, email: "student#{i + 1}@uni.edu",
               password: PASSWORD, role: :student)
end

courses_data = [
  ["CS101", "Introduction to Programming", "Spr 2025"],
  ["CS102", "Data Structures", "Fall 2025"],
  ["CS201", "Databases", "Fall 2025"],
  ["CS202", "Operating Systems", "Spr 2026"],
  ["CS210", "Computer Networks", "Spr 2026"],
  ["CS301", "Software Engineering", "Sum 2026"],
  ["CS302", "Web Development", "Sum 2026"],
  ["CS310", "Machine Learning", "Fall 2026"],
  ["CS320", "Information Security", "Fall 2026"],
  ["CS330", "Cloud Computing", "Fall 2026"]
]

schemes = [
  { "Midterm" => 0.25, "Project" => 0.35, "Final Exam" => 0.40 },
  { "Midterm" => 0.20, "Assignment 1" => 0.15, "Assignment 2" => 0.15, "Project" => 0.20, "Final Exam" => 0.30 },
  { "Quiz" => 0.10, "Homework" => 0.30, "Final Exam" => 0.60 }
]

courses_data.each_with_index do |(code, name, semester), index|
  course = Course.create!(code: code, name: name, semester: semester,
                          catalog_data: "Catalog description for #{name}.")
  items = schemes[index % schemes.size].map do |title, weight|
    course.assessment_items.create!(title: title, weight: weight)
  end

  students.rotate(index).first(6).each do |student|
    enrollment = Enrollment.create!(user: student, course: course)
    items.each do |item|
      Grade.create!(enrollment: enrollment, assessment_item: item, value: rng.rand(45..100))
    end
  end
end

puts "Seeded #{User.instructor.count} instructors, #{User.student.count} students, " \
     "#{Course.count} courses, #{Grade.count} grades."
