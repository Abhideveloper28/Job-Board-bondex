class Job < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: :slugged

  belongs_to :employer, class_name: 'User'
  has_many :applications, dependent: :destroy

  # enum status: { draft: 0, published: 1, filled: 2, expired: 3 }
  enum status: { draft: 0, published: 1, filled: 2, expired: 3 }


  validates :title, :description, :employer, presence: true
  validates :slug, uniqueness: true

  scope :active, -> { where(deleted_at: nil).where.not(status: :expired) }
  scope :search_title, ->(q) { where("title ILIKE ?", "%#{q}%") if q.present? }
  scope :by_category, ->(cat) { where(category: cat) if cat.present? }
  scope :by_location, ->(loc) { where("location ILIKE ?", "%#{loc}%") if loc.present? }

  def soft_delete!
    update!(deleted_at: Time.current, status: "expired")
  end
end
