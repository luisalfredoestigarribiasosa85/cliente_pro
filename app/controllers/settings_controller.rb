class SettingsController < ApplicationController
  def show
    @user = current_user
    @organization = current_organization
    @memberships = @organization.memberships.includes(:user).order(created_at: :asc)
    @invitations = @organization.invitations.pending.recent.includes(:invited_by)
  end

  def update
    @user = current_user
    if @user.update(settings_params)
      redirect_to settings_path, notice: "Configuración actualizada."
    else
      render :show, status: :unprocessable_entity
    end
  end

  def regenerate_api_token
    current_user.regenerate_api_token
    redirect_to settings_path, notice: "Nuevo token de API generado."
  end

  private

  def settings_params
    params.require(:user).permit(:business_name, :email, :subscription_plan, :subscription_status, :subscription_provider, :subscription_ends_at, :subscription_started_at, :external_subscription_id)
  end
end
