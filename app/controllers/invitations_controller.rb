class InvitationsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show accept]
  before_action :set_invitation, only: %i[show accept]
  before_action :set_team_invitation, only: %i[destroy]
  before_action :ensure_team_access, only: %i[create destroy]

  def show
  end

  def create
    @invitation = current_organization.invitations.build(invitation_params.merge(invited_by: current_user))

    if @invitation.save
      InvitationMailer.with(invitation: @invitation).team_invite.deliver_now
      redirect_to settings_path, notice: "Invitación enviada a #{@invitation.email}."
    else
      redirect_to settings_path, alert: @invitation.errors.full_messages.to_sentence
    end
  end

  def accept
    unless user_signed_in?
      redirect_to new_user_session_path(invite_token: @invitation.token), alert: "Inicia sesión para aceptar la invitación."
      return
    end

    if @invitation.accept!(current_user)
      redirect_to root_path, notice: "Ya formas parte del equipo."
    else
      redirect_to invitation_path(token: @invitation.token), alert: "No pudimos aceptar la invitación."
    end
  end

  def destroy
    @invitation.destroy
    redirect_to settings_path, notice: "Invitación cancelada."
  end

  private

  def set_invitation
    token = params[:token].presence || params[:id].presence
    @invitation = Invitation.find_by!(token: token)
  end

  def set_team_invitation
    @invitation = current_organization.invitations.find_by!(token: params[:token])
  end

  def invitation_params
    params.require(:invitation).permit(:email, :role)
  end

  def ensure_team_access
    return if can_manage_team?

    redirect_to settings_path, alert: "No tienes permiso para gestionar invitaciones."
  end
end
