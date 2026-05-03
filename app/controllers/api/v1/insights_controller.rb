module Api
  module V1
    class InsightsController < ApplicationController
      def index
        render json: {
          by_country: by_country_rows,
          by_job_title_country: by_job_title_country_rows
        }
      end

      private

      def by_country_rows
        mins = Employee.group(:country).minimum(:salary)
        maxs = Employee.group(:country).maximum(:salary)
        avgs = Employee.group(:country).average(:salary)
        counts = Employee.group(:country).count

        counts.keys.sort.map do |country|
          {
            country: country,
            min_salary: salary_as_int(mins[country]),
            max_salary: salary_as_int(maxs[country]),
            avg_salary: salary_as_int(avgs[country]),
            employee_count: counts[country]
          }
        end
      end

      def by_job_title_country_rows
        avgs = Employee.group(:job_title, :country).average(:salary)

        avgs.keys.sort.map do |(job_title, country)|
          {
            job_title: job_title,
            country: country,
            avg_salary: salary_as_int(avgs[[job_title, country]])
          }
        end
      end

      def salary_as_int(value)
        return 0 if value.nil?

        value.to_d.round(0).to_i
      end
    end
  end
end
