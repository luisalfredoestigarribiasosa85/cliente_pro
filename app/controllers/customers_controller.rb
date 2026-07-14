class CustomersController < ApplicationController
  before_action :set_customer, only: %i[show edit update destroy]

  def index
    @customers = filtered_customers
  end

  def show
    @reminders = @customer.reminders.recent.limit(5)
  end

  def new
    @customer = current_organization.customers.build
  end

  def edit
  end

  def create
    @customer = current_organization.customers.build(customer_params.merge(user: current_user))

    if @customer.save
      redirect_to @customer, notice: "Cliente creado exitosamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @customer.update(customer_params)
      redirect_to @customer, notice: "Cliente actualizado exitosamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @customer.destroy
    redirect_to customers_url, notice: "Cliente eliminado."
  end

  def export
    customers = filtered_customers
    filename = "clientes-#{Date.current}.csv"

    send_data Customer.to_csv(customers), filename: filename, type: "text/csv"
  end

  def import
    return unless request.post?

    source = params[:import_source].presence || params[:file]&.read

    if source.blank?
      flash.now[:alert] = "Sube un archivo o pega contactos para importar."
      render :import, status: :unprocessable_entity
      return
    end

    @import_result = Customers::Importer.new(current_user, source).call
    notice = "Importación completada: #{@import_result.created} nuevos, #{@import_result.updated} actualizados, #{@import_result.skipped} omitidos."
    flash[:notice] = notice
    flash[:alert] = @import_result.errors.first(3).join(" ") if @import_result.errors.any?
    redirect_to customers_path
  end

  private

  def set_customer
    @customer = current_organization.customers.find(params[:id])
  end

  def filtered_customers
    current_organization.customers
      .search_by(params[:query])
      .by_status(params[:status])
      .recent
  end

  def customer_params
    params.require(:customer).permit(:name, :phone, :status, :notes, :last_contact_date)
  end
end
