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

  describe 'POST /api/v1/employees' do
    it 'creates an employee with valid params' do
      expect do
        post '/api/v1/employees', params: {
          employee: {
            full_name: 'Asha Sharma',
            job_title: 'Engineer',
            country: 'India',
            salary: 95_000
          }
        }
      end.to change(Employee, :count).by(1)

      expect(response).to have_http_status(:created)

      body = JSON.parse(response.body)
      expect(body['full_name']).to eq('Asha Sharma')
      expect(body['job_title']).to eq('Engineer')
      expect(body['country']).to eq('India')
      expect(body['salary'].to_f).to eq(95_000.0)
    end
  end
end
