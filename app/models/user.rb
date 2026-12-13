class User < ApplicationRecord
  has_secure_password
  enum :role, { student: 0, instructor: 1 }

  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments

  PASSWORD_FORMAT = /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}\z/

  before_validation { self.email = email.to_s.strip.downcase }

  validates :name, :surname, :email, presence: true
  validates :name, :surname, length: { maximum: 30 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP },
                    uniqueness: { case_sensitive: false }
  validates :password,
            format: { with: PASSWORD_FORMAT,
                      message: "must be at least 8 characters and include an uppercase letter, a lowercase letter and a number" },
            allow_nil: true
  validate :full_name_length

  def full_name
    "#{name} #{surname}"
  end

  def as_api_json
    { id: id, name: name, surname: surname, email: email }
  end

  private

  def full_name_length
    if name.to_s.length + surname.to_s.length > 50
      errors.add(:base, "Name and surname together must not exceed 50 characters")
    end
  end
end
