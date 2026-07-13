module Api
  module V1
    class CustomersController < BaseController
      before_action :set_customer, only: %i[show update destroy]

      def index
        customers = api_user.customers.search_by(params[:query]).by_status(params[:status]).recent
        render json: customers
      end

      def show
        render json: @customer
      end

      def create
        customer = api_user.customers.build(customer_params)

        if customer.save
          render json: customer, status: :created
        else
          render json: { errors: customer.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @customer.update(customer_params)
          render json: @customer
        else
          render json: { errors: @customer.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @customer.destroy
        head :no_content
      end

      private

      def set_customer
        @customer = api_user.customers.find(params[:id])
      end

      def customer_params
        params.require(:customer).permit(:name, :phone, :status, :notes, :last_contact_date)
      end
    end
  end
end
