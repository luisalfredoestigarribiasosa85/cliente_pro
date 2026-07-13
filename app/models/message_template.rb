class MessageTemplate < ApplicationRecord
  belongs_to :user
  belongs_to :organization

  validates :title, presence: true
  validates :content, presence: true

  before_validation :set_organization, on: :create

  scope :recent, -> { order(created_at: :desc) }

  private

  def set_organization
    self.organization ||= user&.organization
  end
end
