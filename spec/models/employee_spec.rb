require 'rails_helper'

RSpec.describe Employee, type: :model do
  it 'is invalid without a full_name' do
    employee = Employee.new(full_name: nil)
    expect(employee).not_to be_valid
  end

  it 'is invalid without a job_title' do
    employee = Employee.new(full_name: 'Vishal Gupta', country: 'India', job_title: nil)
    expect(employee).not_to be_valid
  end

  it 'is invalid without a country' do
    employee = Employee.new(full_name: 'Vishal Gupta', country: nil)
    expect(employee).not_to be_valid
  end

  it 'is invalid without a salary' do
    employee = Employee.new(full_name: 'Vishal Gupta', job_title: 'Engineer', country: 'India', salary: nil)
    expect(employee).not_to be_valid
  end

  it 'is invalid with a non-positive salary' do
    employee = Employee.new(full_name: 'Vishal Gupta', job_title: 'Engineer', country: 'India', salary: 0)
    expect(employee).not_to be_valid
  end
end
