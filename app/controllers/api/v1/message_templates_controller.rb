module Api
  module V1
    class MessageTemplatesController < BaseController
      before_action :set_template, only: %i[show update destroy]

      def index
        templates = api_user.message_templates.recent
        render json: templates
      end

      def show
        render json: @template
      end

      def create
        template = api_user.message_templates.build(template_params)

        if template.save
          render json: template, status: :created
        else
          render json: { errors: template.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @template.update(template_params)
          render json: @template
        else
          render json: { errors: @template.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @template.destroy
        head :no_content
      end

      private

      def set_template
        @template = api_user.message_templates.find(params[:id])
      end

      def template_params
        params.require(:message_template).permit(:title, :content)
      end
    end
  end
end
