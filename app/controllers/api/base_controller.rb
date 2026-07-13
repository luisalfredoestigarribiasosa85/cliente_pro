module Api
  class BaseController < ActionController::API
    before_action :authenticate_api_user!

    rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

    private

    def current_api_user
      @current_api_user
    end

    def authenticate_api_user!
      token = request.authorization.to_s.remove("Bearer ").presence || request.headers["X-API-Token"].presence || params[:api_token].presence
      @current_api_user = User.find_by(api_token: token)

      return if @current_api_user

      render json: { error: "Unauthorized" }, status: :unauthorized
    end

    def render_not_found
      render json: { error: "Not found" }, status: :not_found
    end
  end
end
