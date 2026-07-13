module Api
  module V1
    class RemindersController < BaseController
      before_action :set_reminder, only: %i[show update destroy]

      def index
        reminders = api_user.reminders.recent
        render json: reminders
      end

      def show
        render json: @reminder
      end

      def create
        reminder = api_user.reminders.build(reminder_params)

        if reminder.save
          render json: reminder, status: :created
        else
          render json: { errors: reminder.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @reminder.update(reminder_params)
          render json: @reminder
        else
          render json: { errors: @reminder.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @reminder.destroy
        head :no_content
      end

      private

      def set_reminder
        @reminder = api_user.reminders.find(params[:id])
      end

      def reminder_params
        params.require(:reminder).permit(:customer_id, :message, :remind_at, :done)
      end
    end
  end
end
