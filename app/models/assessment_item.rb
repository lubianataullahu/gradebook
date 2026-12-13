class AssessmentItem < ApplicationRecord
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :title, :weight, presence: true
  validates :title, length: { maximum: 30 },
                    uniqueness: { scope: :course_id, message: "already exists in this course" }
  validates :weight, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 },
                     allow_nil: true
  validate :total_weight_not_over_100

  private

  def total_weight_not_over_100
    return if course.nil? || weight.nil?
    others = course.assessment_items.where.not(id: id).sum(:weight)
    if others + weight > 1.001
      errors.add(:weight, "would make the course total exceed 100%")
    end
  end
end
