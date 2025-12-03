class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum role: { job_seeker: 0, employer: 1 }

  has_one :job_seeker_profile, dependent: :destroy
  has_one :employer_profile, dependent: :destroy
  has_many :jobs, foreign_key: :employer_id, dependent: :destroy
  has_many :applications, foreign_key: :applicant_id, dependent: :destroy

  # validations
  validates :role, presence: true
end