module Api
  module V1
    class EmployeesController < ApplicationController
      def index
        render json: Employee.order(:id)
      end
    end
  end
end
