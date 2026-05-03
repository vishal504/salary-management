module Api
  module V1
    class EmployeesController < ApplicationController
      def index
        page = [params.fetch(:page, 1).to_i, 1].max
        raw_per_page = params.fetch(:per_page, 25).to_i
        per_page = [[raw_per_page, 1].max, 100].min

        scope = Employee.order(:id)
        scope = apply_search_filter(scope, params[:search])
        total_count = scope.count
        employees = scope.offset((page - 1) * per_page).limit(per_page)
        total_pages = total_count.zero? ? 0 : (total_count.to_f / per_page).ceil

        render json: {
          employees: employees.as_json,
          meta: {
            page: page,
            per_page: per_page,
            total_count: total_count,
            total_pages: total_pages
          }
        }
      end

      def show
        employee = Employee.find(params[:id])
        render json: employee
      end

      def create
        employee = Employee.create!(employee_params)
        render json: employee, status: :created
      end

      def update
        employee = Employee.find(params[:id])
        employee.update!(employee_params)
        render json: employee
      end

      def destroy
        employee = Employee.find(params[:id])
        employee.destroy!
        head :no_content
      end

      private

      def apply_search_filter(scope, raw_search)
        term = raw_search.to_s.strip
        return scope if term.blank?

        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(term.downcase)}%"
        scope.where(
          'LOWER(full_name) LIKE :p OR LOWER(job_title) LIKE :p OR LOWER(country) LIKE :p',
          p: pattern
        )
      end

      def employee_params
        params.require(:employee).permit(:full_name, :job_title, :country, :salary, :email, :department, :currency)
      end
    end
  end
end
