module Api
  module V1
    class BaseController < Api::BaseController
      private

      def api_user
        current_api_user
      end
    end
  end
end
