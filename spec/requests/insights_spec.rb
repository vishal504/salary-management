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
        department: 'Engineering',
        currency: 'INR'
      )
      Employee.create!(
        full_name: 'Two India',
        job_title: 'Engineer',
        country: 'India',
        salary: 200_000,
        email: 'two.india@example.com',
        department: 'Engineering',
        currency: 'INR'
      )
      Employee.create!(
        full_name: 'One USA',
        job_title: 'Manager',
        country: 'USA',
        salary: 100_000,
        email: 'one.usa@example.com',
        department: 'Operations',
        currency: 'USD'
      )

      get '/api/v1/insights'

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)

      expect(body['by_country']).to match_array(
        [
          {
            'country' => 'India',
            'currency' => 'INR',
            'min_salary' => 50_000,
            'max_salary' => 200_000,
            'avg_salary' => 125_000,
            'median_salary' => 125_000,
            'employee_count' => 2
          },
          {
            'country' => 'USA',
            'currency' => 'USD',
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
            'currency' => 'INR',
            'avg_salary' => 125_000
          },
          {
            'job_title' => 'Manager',
            'country' => 'USA',
            'currency' => 'USD',
            'avg_salary' => 100_000
          }
        ]
      )
    end

    it 'splits by_country aggregations when the same country has multiple currencies' do
      Employee.create!(
        full_name: 'Local Indian',
        job_title: 'Engineer',
        country: 'India',
        salary: 50_000,
        email: 'local.in@example.com',
        department: 'Engineering',
        currency: 'INR'
      )
      Employee.create!(
        full_name: 'Expat in India',
        job_title: 'Engineer',
        country: 'India',
        salary: 100_000,
        email: 'expat.in@example.com',
        department: 'Engineering',
        currency: 'USD'
      )

      get '/api/v1/insights'

      body = JSON.parse(response.body)
      india_rows = body['by_country'].select { |row| row['country'] == 'India' }

      expect(india_rows.map { |row| row['currency'] }).to contain_exactly('INR', 'USD')
      expect(india_rows.find { |row| row['currency'] == 'INR' }['employee_count']).to eq(1)
      expect(india_rows.find { |row| row['currency'] == 'USD' }['employee_count']).to eq(1)
    end

    it 'returns the top 5 highest-average-paying job titles globally' do
      titles_with_salaries = {
        'Director'   => [300_000, 280_000],
        'Manager'    => [180_000, 220_000],
        'Engineer'   => [120_000, 100_000],
        'Designer'   => [95_000, 105_000],
        'Analyst'    => [75_000, 85_000],
        'Recruiter'  => [60_000, 70_000]
      }

      i = 0
      titles_with_salaries.each do |title, salaries|
        salaries.each do |salary|
          Employee.create!(
            full_name: "Person #{i}",
            job_title: title,
            country: 'India',
            salary: salary,
            email: "p#{i}@example.com",
            department: 'Engineering',
            currency: 'INR'
          )
          i += 1
        end
      end

      get '/api/v1/insights'
      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      titles = body['top_paying_job_titles']
      expect(titles).to be_an(Array)
      expect(titles.size).to eq(5)

      expect(titles.map { |row| row['job_title'] }).to eq(
        %w[Director Manager Engineer Designer Analyst]
      )

      expect(titles.first).to eq(
        'job_title' => 'Director',
        'currency' => 'INR',
        'avg_salary' => 290_000,
        'employee_count' => 2
      )
    end
  end
end
