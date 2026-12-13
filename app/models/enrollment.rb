class Enrollment < ApplicationRecord
  belongs_to :user
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :user_id, uniqueness: { scope: :course_id, message: "is already registered in this course" }
  validate :user_must_be_student

  def overall_grade
    by_item = grades.index_by(&:assessment_item_id)
    course.assessment_items.sum { |item| item.weight * (by_item[item.id]&.value || 0) }.round(2)
  end

  def fully_graded?
    course.weights_complete? && grades.count == course.assessment_items.count
  end

  private

  def user_must_be_student
    errors.add(:user, "must be a student") if user && !user.student?
  end
end
