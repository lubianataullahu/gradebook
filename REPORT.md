# Gradebook: CS403 Project Report

Author: Lubiana Taullahu
Repository: https://github.com/lubianataullahu/gradebook
Live application: https://gradebook-yx55.onrender.com

## 1. Project discussion

### Overview
Gradebook is a prototype grade-keeping system built with Ruby on Rails 8. One instructor manages
courses, assessment items, students, enrollments and grades. Students log in to see their own
grades and the computed overall grade per course. Public visitors can browse the courses of the
last five semesters and see grade statistics.

### Design decisions
- **Single users table with a role column.** Instructors and students share one table
  (`role`: student or instructor). The requirement that an email is unique across students and the
  instructor becomes a single uniqueness constraint, and there is one login flow. Adding a new role
  later (for example a teaching assistant) needs one enum value and a new controller namespace.
- **Enrollment as a join model.** A student registers in a course through `enrollments`. Grades
  belong to an enrollment and an assessment item, so a grade can only exist for a registered
  student and an item of that same course. The model enforces this.
- **Business rules live in models and services, not in controllers.** Validations, overall grade
  computation (`Enrollment#overall_grade`), course statistics (`Course#grade_statistics`), semester
  parsing (`Semester`), transcript building (`Transcript`) and batch grade submission
  (`GradeSubmission`) are shared by the web UI and the JSON API. Student parameter handling is a
  shared concern (`StudentParams`). This keeps the application DRY across API and UI and makes it
  easy to evolve.
- **Namespaced controllers.** `Instructor::`, `Student::` and `Api::` namespaces separate
  privileges. Every controller requires login by default, and the namespace base controllers
  require the correct role.
- **Semester format.** Because the semester field is limited to 10 characters, semesters use short
  season names such as "Fall 2026" or "Spr 2026". A `Semester` helper parses them so semesters sort
  chronologically for the "last five semesters" list and for transcript ranges.
- **Weights.** Weights are stored as floats between 0 and 1. A new item is rejected if it would
  push the course total above 100%. The course page warns while the total is below 100%.
- **Authentication.** Passwords are stored with `has_secure_password` (bcrypt). The API accepts the
  browser session or HTTP Basic credentials.
- **Atomic grade submission.** The Submit Grade API validates the whole list first and saves it in
  one transaction, so either all grades are stored or none are.
- **Rich client.** The semester combo box filters rows in the browser. The Statistics link opens a
  Bootstrap modal that fetches JSON from a public endpoint.

### Possible future enhancements
Multiple instructors, course offerings separate from course definitions, grade history and audit
log, API tokens instead of Basic auth, pagination, an automated test suite.

## 2. Database ER diagram

```mermaid
erDiagram
    USERS ||--o{ ENROLLMENTS : "registers (students)"
    COURSES ||--o{ ENROLLMENTS : "has"
    COURSES ||--o{ ASSESSMENT_ITEMS : "defines"
    ENROLLMENTS ||--o{ GRADES : "receives"
    ASSESSMENT_ITEMS ||--o{ GRADES : "is graded in"

    USERS {
        integer id PK
        string name
        string surname
        string email UK
        string password_digest
        integer role "0 student, 1 instructor"
    }
    COURSES {
        integer id PK
        string code UK
        string name
        string semester
        text catalog_data
    }
    ASSESSMENT_ITEMS {
        integer id PK
        integer course_id FK
        string title
        float weight
    }
    ENROLLMENTS {
        integer id PK
        integer user_id FK
        integer course_id FK
    }
    GRADES {
        integer id PK
        integer enrollment_id FK
        integer assessment_item_id FK
        integer value
    }
```

Unique indexes: `users.email`, `courses.code`, `assessment_items(course_id, title)`,
`enrollments(user_id, course_id)`, `grades(enrollment_id, assessment_item_id)`.

## 3. Project documentation

### Technology
Ruby on Rails 8, ERB templates, Bootstrap 5 (CDN), SQLite (development and test), PostgreSQL
(production), deployed on Render.

### Run locally
```bash
bundle install
bin/rails db:migrate db:seed
bin/rails server    # http://localhost:3000
```

### Demo accounts (password for all: Password123)
| Role | Email |
|---|---|
| Instructor | instructor@uni.edu, instructor2@uni.edu |
| Student | student1@uni.edu ... student10@uni.edu |

Seed data: 2 instructors, 10 students, 10 courses, 60 enrollments and 180 grades.

### Web pages
| URL | Access | Purpose |
|---|---|---|
| /welcome | public | Courses of the last five semesters, semester filter, statistics popup, roster link |
| /login | public | Login |
| /instructor | instructor | Main page |
| /instructor/profile/edit | instructor | Change name, surname, email, password |
| /instructor/students | instructor | CRUD for students |
| /instructor/courses | instructor | CRUD for courses and assessment items |
| /instructor/courses/:id/enrollments | instructor | Students registered in a course (list, add, remove) |
| /instructor/courses/:id/enrollments/:eid/grades | instructor | List, add, update, delete grades of one student |
| /student | student | Registered courses with overall grade |
| /student/enrollments/:id | student | Grades for one course (read only) |

Any protected URL redirects to the login page when not logged in. Logging out redirects to /welcome.

### Validations
Implemented in the models (`User`, `Course`, `AssessmentItem`, `Grade`, `Enrollment`):
- Users: name, surname, email, password present. Name and surname at most 30 characters each, 50
  combined. Email format and unique (case insensitive) across all users. Password at least 8
  characters with an uppercase letter, a lowercase letter and a digit.
- Courses: code (5 or 6 characters, unique), name (at most 50), semester (at most 10, parseable),
  catalog data (at most 500).
- Assessment items: title (at most 30, unique per course) and weight (0 to 1) present. The course
  total may not exceed 100%.
- Grades: present, integer from 0 to 120, one per student and assessment item, and the item must
  belong to the enrolled course.

### Overall grade
`overall = sum(weight * grade)` over the course's assessment items. Example: 0.25*80 + 0.35*70 +
0.40*90 = 80.5. Items without a grade count as 0 and the UI marks the result "(in progress)".

### JSON API
Authentication: browser session or HTTP Basic (`curl -u email:password`).

**Student transcript**: `GET /api/students/:student_id/transcript?start_semester=&end_semester=`
Instructor, or the student themself. Both semesters are optional. Returns courses grouped per semester.
```bash
curl -u instructor@uni.edu:Password123 "https://gradebook-yx55.onrender.com/api/students/3/transcript"
```

**Submit grades**: `POST /api/grades` (instructor). All or nothing.
```bash
curl -u instructor@uni.edu:Password123 -H "Content-Type: application/json" \
  -X POST https://gradebook-yx55.onrender.com/api/grades \
  -d '{"grades":[{"student_id":3,"course_code":"CS101","semester":"Spr 2025","assessment_title":"Midterm","grade":88}]}'
```
Responses: 201 `{"submitted": n}`, or 422 `{"errors":[{"index":0,"errors":["..."]}]}`.

**Students ICRUD** (instructor): `GET /api/students`, `GET /api/students/:id`,
`POST /api/students`, `PATCH /api/students/:id`, `DELETE /api/students/:id`.
Body for create and update: `{"user":{"name":"","surname":"","email":"","password":""}}`.

Status codes: 401 not authenticated, 403 not allowed, 404 not found, 400 missing parameter,
422 validation errors.

### Public statistics endpoint
`GET /stats/courses/:id` returns count, min, max, mean and standard deviation of the grades of a
course (used by the Statistics popup).

### Deployment
Render Web Service (Ruby) plus Render PostgreSQL. Build command:
`bundle install && bundle exec rails assets:precompile && bundle exec rails db:migrate db:seed`.
Start command: `bundle exec puma -C config/puma.rb`. Environment variables: `RAILS_ENV`,
`DATABASE_URL`, `RAILS_MASTER_KEY`. The seed file does nothing when users already exist.
