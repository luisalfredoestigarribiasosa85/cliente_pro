class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :ensure_account_defaults
  helper_method :current_organization, :current_business

  private

  def current_business
    current_organization&.name || current_user&.business_name
  end

  def current_organization
    return unless current_user

    current_user.organization || current_user.ensure_primary_organization!
  end

  def scope_to_user
    yield(current_user)
  end

  def ensure_account_defaults
    return unless current_user

    updates = {}
    updates[:subscription_plan] = "free" if current_user.subscription_plan.blank?
    updates[:subscription_status] = "active" if current_user.subscription_status.blank?

    current_user.regenerate_api_token if current_user.api_token.blank?
    current_user.update!(updates) if updates.any?
    current_user.ensure_primary_organization! if current_user.organization.blank?
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:business_name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:business_name])
  end
end
