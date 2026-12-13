class Course < ApplicationRecord
  has_many :assessment_items, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments, source: :user
  has_many :grades, through: :enrollments

  validates :code, :name, :semester, presence: true
  validates :code, length: { in: 5..6 }, uniqueness: true
  validates :name, length: { maximum: 50 }
  validates :semester, length: { maximum: 10 }
  validates :catalog_data, length: { maximum: 500 }
  validate :semester_must_be_parseable

  def total_weight
    assessment_items.sum(:weight)
  end

  def weights_complete?
    (total_weight - 1.0).abs < 0.001
  end

  def grade_statistics
    values = grades.pluck(:value)
    return { count: 0, min: nil, max: nil, mean: nil, std_dev: nil } if values.empty?

    mean = values.sum.to_f / values.size
    variance = values.sum { |v| (v - mean)**2 } / values.size
    { count: values.size, min: values.min, max: values.max,
      mean: mean.round(2), std_dev: Math.sqrt(variance).round(2) }
  end

  private

  def semester_must_be_parseable
    return if semester.blank? || Semester.valid?(semester)
    errors.add(:semester, "must look like 'Fall 2026', 'Spr 2026' or 'Sum 2026'")
  end
end
