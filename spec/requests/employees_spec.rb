require 'rails_helper'

RSpec.describe 'Employees API', type: :request do
  describe 'GET /api/v1/employees' do
    it 'returns all employees' do
      Employee.create!(
        full_name: 'Vishal Gupta',
        job_title: 'Engineer',
        country: 'India',
        salary: 100_000
      )
      Employee.create!(
        full_name: 'Neha Gupta',
        job_title: 'Manager',
        country: 'India',
        salary: 120_000
      )

      get '/api/v1/employees'

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body.size).to eq(2)
      expect(body.map { |employee| employee['full_name'] }).to contain_exactly('Vishal Gupta', 'Neha Gupta')
    end
  end
end
