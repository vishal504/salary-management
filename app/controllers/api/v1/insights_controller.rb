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
        mins = Employee.group(:country, :currency).minimum(:salary)
        maxs = Employee.group(:country, :currency).maximum(:salary)
        avgs = Employee.group(:country, :currency).average(:salary)
        counts = Employee.group(:country, :currency).count
        medians = medians_by_country_currency

        counts.keys.sort.map do |(country, currency)|
          key = [country, currency]
          {
            country: country,
            currency: currency,
            min_salary: salary_as_int(mins[key]),
            max_salary: salary_as_int(maxs[key]),
            avg_salary: salary_as_int(avgs[key]),
            median_salary: salary_as_int(medians[key]),
            employee_count: counts[key]
          }
        end
      end

      def by_job_title_country_rows
        avgs = Employee.group(:job_title, :country, :currency).average(:salary)

        avgs.keys.sort.map do |(job_title, country, currency)|
          {
            job_title: job_title,
            country: country,
            currency: currency,
            avg_salary: salary_as_int(avgs[[job_title, country, currency]])
          }
        end
      end

      def top_paying_job_titles_rows
        avgs = Employee.group(:job_title, :currency).average(:salary)
        counts = Employee.group(:job_title, :currency).count

        avgs
          .sort_by { |(title, currency), avg| [-avg.to_d, title, currency] }
          .first(TOP_PAYING_JOB_TITLES_LIMIT)
          .map do |(title, currency), avg|
            {
              job_title: title,
              currency: currency,
              avg_salary: salary_as_int(avg),
              employee_count: counts[[title, currency]]
            }
          end
      end

      def medians_by_country_currency
        Employee.pluck(:country, :currency, :salary).group_by { |row| [row[0], row[1]] }.transform_values do |triples|
          sorted = triples.map { |row| row[2] }.sort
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
