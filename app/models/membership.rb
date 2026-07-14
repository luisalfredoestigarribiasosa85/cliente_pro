class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :organization

  enum :role, { owner: 0, admin: 1, member: 2 }, prefix: true

  validates :user_id, uniqueness: true

  def role_label
    case role
    when "owner" then "Propietario"
    when "admin" then "Administrador"
    when "member" then "Miembro"
    else role.to_s.humanize
    end
  end
end
