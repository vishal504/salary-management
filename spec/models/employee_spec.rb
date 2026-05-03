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

  it 'is invalid without an email' do
    employee = Employee.new(
      full_name: 'Vishal Gupta',
      job_title: 'Engineer',
      country: 'India',
      salary: 100_000,
      department: 'Engineering',
      email: nil
    )
    expect(employee).not_to be_valid
    expect(employee.errors[:email]).to be_present
  end

  it 'is invalid with a malformed email' do
    employee = Employee.new(
      full_name: 'Vishal Gupta',
      job_title: 'Engineer',
      country: 'India',
      salary: 100_000,
      department: 'Engineering',
      email: 'not-an-email'
    )
    expect(employee).not_to be_valid
    expect(employee.errors[:email]).to be_present
  end

  it 'is invalid when email is already taken (case-insensitive)' do
    Employee.create!(
      full_name: 'Vishal Gupta',
      job_title: 'Engineer',
      country: 'India',
      salary: 100_000,
      department: 'Engineering',
      email: 'vishal@example.com',
      currency: 'INR'
    )

    duplicate = Employee.new(
      full_name: 'Other Person',
      job_title: 'Designer',
      country: 'USA',
      salary: 90_000,
      department: 'Design',
      email: 'VISHAL@EXAMPLE.COM',
      currency: 'USD'
    )

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:email]).to be_present
  end

  it 'is invalid without a department' do
    employee = Employee.new(
      full_name: 'Vishal Gupta',
      job_title: 'Engineer',
      country: 'India',
      salary: 100_000,
      email: 'vishal@example.com',
      department: nil
    )
    expect(employee).not_to be_valid
    expect(employee.errors[:department]).to be_present
  end

  it 'is invalid without a currency' do
    employee = Employee.new(
      full_name: 'Vishal Gupta',
      job_title: 'Engineer',
      country: 'India',
      salary: 100_000,
      email: 'vishal@example.com',
      department: 'Engineering',
      currency: nil
    )
    expect(employee).not_to be_valid
    expect(employee.errors[:currency]).to be_present
  end

  it 'is invalid with a malformed currency code' do
    %w[us usd USDD 12A].each do |bad|
      employee = Employee.new(
        full_name: 'Vishal Gupta',
        job_title: 'Engineer',
        country: 'India',
        salary: 100_000,
        email: "vishal+#{bad}@example.com",
        department: 'Engineering',
        currency: bad
      )
      expect(employee).not_to be_valid, "expected #{bad.inspect} to be invalid"
      expect(employee.errors[:currency]).to be_present
    end
  end

  it 'is valid with a 3-letter uppercase ISO currency code' do
    employee = Employee.new(
      full_name: 'Vishal Gupta',
      job_title: 'Engineer',
      country: 'India',
      salary: 100_000,
      email: 'vishal@example.com',
      department: 'Engineering',
      currency: 'INR'
    )
    expect(employee).to be_valid
  end

  it 'is invalid when salary contains non-numeric characters' do
    %w[100abc abc123 100.5.5 abc].each do |bad|
      employee = Employee.new(
        full_name: 'Vishal Gupta',
        job_title: 'Engineer',
        country: 'India',
        salary: bad,
        email: "vishal+#{bad.tr('.', '_')}@example.com",
        department: 'Engineering',
        currency: 'INR'
      )
      expect(employee).not_to be_valid, "expected salary #{bad.inspect} to be invalid"
      expect(employee.errors[:salary]).to be_present
    end
  end
end
