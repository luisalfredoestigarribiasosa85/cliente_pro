class DashboardController < ApplicationController
  def index
    @customers = current_organization.customers
    @total_customers = @customers.count
    @customers_by_status = @customers.group(:status).count
    @customers_needing_follow_up = @customers.overdue_follow_up.count
    @pending_reminders = current_organization.reminders.pending.upcoming.limit(5)
    @recent_customers = @customers.recent.limit(5)
    @overdue_reminders = current_organization.reminders.overdue.count
  end
end
