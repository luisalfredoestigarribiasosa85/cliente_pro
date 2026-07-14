class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_secure_token :api_token

  has_one :membership, dependent: :destroy
  has_one :organization, through: :membership

  has_many :customers, dependent: :destroy
  has_many :reminders, dependent: :destroy
  has_many :message_templates, dependent: :destroy
  has_many :sent_invitations, class_name: "Invitation", foreign_key: :invited_by_id, dependent: :nullify

  validates :business_name, presence: true

  after_create :ensure_primary_organization!
  after_update :sync_organization_name, if: :saved_change_to_business_name?

  enum :subscription_plan, { free: "free", premium: "premium" }, prefix: true
  enum :subscription_status, { active: "active", past_due: "past_due", canceled: "canceled" }, prefix: true

  def subscription_active?
    subscription_status_active?
  end

  def plan_name
    subscription_plan == "premium" ? "Premium" : "Gratuito"
  end

  def subscription_status_label
    case subscription_status
    when "active"
      "Activo"
    when "past_due"
      "Pago pendiente"
    when "canceled"
      "Cancelado"
    else
      subscription_status.present? ? subscription_status.to_s.humanize : "Sin estado"
    end
  end

  def ensure_primary_organization!
    return organization if organization.present?

    invite =
      if Current.invite_token.present?
        Invitation.pending.find_by(token: Current.invite_token)
      else
        Invitation.pending.find_by(email: email)
      end

    if invite&.email&.casecmp?(email) && invite.accept!(self)
      return organization
    end

    organization_record = Organization.create!(name: business_name)
    Membership.create!(user: self, organization: organization_record, role: :owner)
    organization_record
  end

  def sync_organization_name
    organization&.update(name: business_name) if membership&.role_owner?
  end
end
