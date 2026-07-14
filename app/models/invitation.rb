require "securerandom"

class Invitation < ApplicationRecord
  belongs_to :organization
  belongs_to :invited_by, class_name: "User"

  enum :role, { owner: 0, admin: 1, member: 2 }, prefix: true

  before_validation :generate_token, on: :create
  before_validation :set_expiration, on: :create

  validates :email, presence: true, uniqueness: { scope: :organization_id, case_sensitive: false }
  validates :token, presence: true, uniqueness: true

  scope :pending, -> { where(accepted_at: nil).where("expires_at IS NULL OR expires_at > ?", Time.current) }
  scope :accepted, -> { where.not(accepted_at: nil) }
  scope :recent, -> { order(created_at: :desc) }

  def accepted?
    accepted_at.present?
  end

  def role_label
    case role
    when "owner" then "Propietario"
    when "admin" then "Administrador"
    when "member" then "Miembro"
    else role.to_s.humanize
    end
  end

  def expired?
    expires_at.present? && expires_at <= Time.current
  end

  def accept!(user)
    return false unless pending?
    return false unless user.email.casecmp?(email)
    return false if user.membership.present?

    transaction do
      user.create_membership!(organization: organization, role: role)
      update!(accepted_at: Time.current)
    end
  end

  def pending?
    !accepted? && !expired?
  end

  private

  def generate_token
    self.token ||= SecureRandom.urlsafe_base64(32)
  end

  def set_expiration
    self.expires_at ||= 7.days.from_now
  end
end
