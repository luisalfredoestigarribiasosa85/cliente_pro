class RemindersController < ApplicationController
  before_action :set_reminder, only: %i[edit update destroy toggle_done]

  def index
    @reminders = current_organization.reminders.recent
    @pending_reminders = current_organization.reminders.pending.upcoming
    @overdue_reminders = current_organization.reminders.overdue
  end

  def new
    @reminder = current_organization.reminders.build(user: current_user)
    @reminder.remind_at = (Time.zone.now + 1.hour).change(sec: 0)
  end

  def edit
  end

  def create
    @reminder = current_organization.reminders.build(reminder_params.merge(user: current_user))

    if @reminder.save
      redirect_to reminders_path, notice: "Recordatorio creado exitosamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @reminder.update(reminder_params)
      redirect_to reminders_path, notice: "Recordatorio actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @reminder.destroy
    redirect_to reminders_path, notice: "Recordatorio eliminado."
  end

  def toggle_done
    @reminder.update(done: !@reminder.done)
    redirect_to reminders_path, notice: @reminder.done ? "Recordatorio completado." : "Recordatorio reabierto."
  end

  private

  def set_reminder
    @reminder = current_organization.reminders.find(params[:id])
  end

  def reminder_params
    params.require(:reminder).permit(:customer_id, :message, :remind_at, :done)
  end
end
