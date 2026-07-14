class MembershipsController < ApplicationController
  before_action :ensure_team_access
  before_action :set_membership

  def update
    if @membership.user_id == current_user.id
      redirect_to settings_path, alert: "No puedes cambiar tu propio rol desde aquí."
      return
    end

    if @membership.update(membership_params)
      redirect_to settings_path, notice: "Rol actualizado correctamente."
    else
      redirect_to settings_path, alert: @membership.errors.full_messages.to_sentence
    end
  end

  def destroy
    if @membership.user_id == current_user.id
      redirect_to settings_path, alert: "No puedes quitarte a ti mismo del equipo."
      return
    end

    @membership.destroy
    redirect_to settings_path, notice: "Miembro eliminado del equipo."
  end

  private

  def ensure_team_access
    return if can_manage_team?

    redirect_to settings_path, alert: "No tienes permiso para gestionar el equipo."
  end

  def set_membership
    @membership = current_organization.memberships.find(params[:id])
  end

  def membership_params
    params.require(:membership).permit(:role)
  end
end
