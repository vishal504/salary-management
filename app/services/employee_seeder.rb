# frozen_string_literal: true

class EmployeeSeeder
  BATCH_SIZE = 2_000

  JOB_TITLES = %w[Engineer Manager Designer Analyst Director].freeze
  COUNTRIES = %w[India USA Germany UK Canada Australia].freeze

  def self.seed!(count: 10_000)
    new(count: count).call
  end

  def initialize(count:)
    @count = count
  end

  def call
    first_names = load_lines('db/first_names.txt')
    last_names = load_lines('db/last_names.txt')

    raise ArgumentError, 'db/first_names.txt must contain at least one line' if first_names.empty?
    raise ArgumentError, 'db/last_names.txt must contain at least one line' if last_names.empty?

    now = Time.current

    (0...@count).each_slice(BATCH_SIZE) do |slice|
      rows = slice.map do
        {
          full_name: "#{first_names.sample} #{last_names.sample}",
          job_title: JOB_TITLES.sample,
          country: COUNTRIES.sample,
          salary: rand(30_000..200_000),
          created_at: now,
          updated_at: now
        }
      end

      Employee.insert_all(rows)
    end
  end

  private

  def load_lines(relative)
    path = Rails.root.join(relative)
    raise ArgumentError, "missing #{relative}" unless path.file?

    path.readlines.map(&:strip).reject(&:empty?)
  end
end
