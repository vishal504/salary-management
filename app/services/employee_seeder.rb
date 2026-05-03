# frozen_string_literal: true

class EmployeeSeeder
  BATCH_SIZE = 2_000

  JOB_TITLES = %w[Engineer Manager Designer Analyst Director].freeze
  COUNTRIES = %w[India USA Germany UK Canada Australia].freeze
  DEPARTMENTS = %w[Engineering Sales Marketing Finance HR Operations].freeze

  COUNTRY_CURRENCY = {
    'India' => 'INR',
    'USA' => 'USD',
    'Germany' => 'EUR',
    'UK' => 'GBP',
    'Canada' => 'CAD',
    'Australia' => 'AUD'
  }.freeze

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
    email_offset = Employee.maximum(:id).to_i

    (0...@count).each_slice(BATCH_SIZE) do |slice|
      rows = slice.map do |i|
        first = first_names.sample
        last = last_names.sample
        unique_id = email_offset + i + 1
        country = COUNTRIES.sample

        {
          full_name: "#{first} #{last}",
          job_title: JOB_TITLES.sample,
          country: country,
          salary: rand(30_000..200_000),
          email: "#{first.downcase}.#{last.downcase}.#{unique_id}@example.com",
          department: DEPARTMENTS.sample,
          currency: COUNTRY_CURRENCY.fetch(country),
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
