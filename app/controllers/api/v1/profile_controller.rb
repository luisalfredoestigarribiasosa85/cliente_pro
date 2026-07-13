module Api
  module V1
    class ProfileController < BaseController
      def show
        render json: {
          business_name: api_user.business_name,
          email: api_user.email,
          plan: api_user.subscription_plan,
          plan_name: api_user.plan_name,
          subscription_status: api_user.subscription_status,
          subscription_status_label: api_user.subscription_status_label
        }
      end
    end
  end
end
