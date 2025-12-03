class Application < ApplicationRecord
  has_one_attached :resume
  belongs_to :job
  belongs_to :applicant, class_name: 'User'

  enum status: { pending: 0, reviewing: 1, accepted: 2, rejected: 3 }

  validates :job, :applicant, presence: true
end
