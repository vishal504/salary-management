require 'rails_helper'

RSpec.describe 'Insights API', type: :request do
  describe 'GET /api/v1/insights' do
    it 'returns salary aggregations by country and by job title and country' do
      Employee.create!(
        full_name: 'One India',
        job_title: 'Engineer',
        country: 'India',
        salary: 50_000,
        email: 'one.india@example.com',
        department: 'Engineering'
      )
      Employee.create!(
        full_name: 'Two India',
        job_title: 'Engineer',
        country: 'India',
        salary: 200_000,
        email: 'two.india@example.com',
        department: 'Engineering'
      )
      Employee.create!(
        full_name: 'One USA',
        job_title: 'Manager',
        country: 'USA',
        salary: 100_000,
        email: 'one.usa@example.com',
        department: 'Operations'
      )

      get '/api/v1/insights'

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)

      expect(body['by_country']).to match_array(
        [
          {
            'country' => 'India',
            'min_salary' => 50_000,
            'max_salary' => 200_000,
            'avg_salary' => 125_000,
            'median_salary' => 125_000,
            'employee_count' => 2
          },
          {
            'country' => 'USA',
            'min_salary' => 100_000,
            'max_salary' => 100_000,
            'avg_salary' => 100_000,
            'median_salary' => 100_000,
            'employee_count' => 1
          }
        ]
      )

      expect(body['by_job_title_country']).to match_array(
        [
          {
            'job_title' => 'Engineer',
            'country' => 'India',
            'avg_salary' => 125_000
          },
          {
            'job_title' => 'Manager',
            'country' => 'USA',
            'avg_salary' => 100_000
          }
        ]
      )
    end
  end
end
