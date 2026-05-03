module Api
  module V1
    class InsightsController < ApplicationController
      TOP_PAYING_JOB_TITLES_LIMIT = 5

      def index
        render json: {
          by_country: by_country_rows,
          by_job_title_country: by_job_title_country_rows,
          top_paying_job_titles: top_paying_job_titles_rows
        }
      end

      private

      def by_country_rows
        mins = Employee.group(:country).minimum(:salary)
        maxs = Employee.group(:country).maximum(:salary)
        avgs = Employee.group(:country).average(:salary)
        counts = Employee.group(:country).count
        medians = medians_by_country

        counts.keys.sort.map do |country|
          {
            country: country,
            min_salary: salary_as_int(mins[country]),
            max_salary: salary_as_int(maxs[country]),
            avg_salary: salary_as_int(avgs[country]),
            median_salary: salary_as_int(medians[country]),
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

      def top_paying_job_titles_rows
        avgs = Employee.group(:job_title).average(:salary)
        counts = Employee.group(:job_title).count

        avgs
          .sort_by { |title, avg| [-avg.to_d, title] }
          .first(TOP_PAYING_JOB_TITLES_LIMIT)
          .map do |title, avg|
            {
              job_title: title,
              avg_salary: salary_as_int(avg),
              employee_count: counts[title]
            }
          end
      end

      def medians_by_country
        Employee.pluck(:country, :salary).group_by(&:first).transform_values do |pairs|
          sorted = pairs.map { |(_country, salary)| salary }.sort
          median_of(sorted)
        end
      end

      def median_of(sorted_values)
        size = sorted_values.size
        return 0 if size.zero?

        if size.odd?
          sorted_values[size / 2]
        else
          (sorted_values[size / 2 - 1] + sorted_values[size / 2]) / 2.0
        end
      end

      def salary_as_int(value)
        return 0 if value.nil?

        value.to_d.round(0).to_i
      end
    end
  end
end
