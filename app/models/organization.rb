require "securerandom"

class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships

  has_many :customers, dependent: :destroy
  has_many :reminders, dependent: :destroy
  has_many :message_templates, dependent: :destroy
  has_many :invitations, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  before_validation :set_slug, on: :create

  private

  def set_slug
    self.slug ||= "#{name.to_s.parameterize.presence || 'organization'}-#{SecureRandom.hex(4)}"
  end
end
