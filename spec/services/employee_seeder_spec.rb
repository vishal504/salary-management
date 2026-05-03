require 'rails_helper'

RSpec.describe 'EmployeeSeeder' do
  before { Employee.delete_all }

  describe '.seed!' do
    it 'inserts 10,000 employees from name files using insert_all in under 5 seconds' do
      expect(Rails.root.join('db/first_names.txt')).to be_exist
      expect(Rails.root.join('db/last_names.txt')).to be_exist
      expect(Employee.count).to eq(0)

      start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      EmployeeSeeder.seed!(count: 10_000)
      elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start

      expect(Employee.count).to eq(10_000)
      expect(elapsed).to be < 5.0

      first_names = Rails.root.join('db/first_names.txt').readlines.map(&:strip).reject(&:empty?).to_set
      last_names = Rails.root.join('db/last_names.txt').readlines.map(&:strip).reject(&:empty?).to_set

      Employee.limit(200).find_each do |employee|
        first, _space, last = employee.full_name.partition(' ')
        expect(first_names).to include(first)
        expect(last_names).to include(last)
      end
    end

    it 'populates email and department on every seeded row with unique emails' do
      EmployeeSeeder.seed!(count: 500)

      expect(Employee.where(email: nil).count).to eq(0)
      expect(Employee.where(department: nil).count).to eq(0)

      expect(Employee.distinct.count(:email)).to eq(Employee.count)

      Employee.limit(50).find_each do |employee|
        expect(employee.email).to match(URI::MailTo::EMAIL_REGEXP)
        expect(employee.department).to be_present
      end
    end
  end
end
