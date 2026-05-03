require 'rails_helper'

RSpec.describe 'Employees API', type: :request do
  describe 'GET /api/v1/employees' do
    it 'returns all employees' do
      Employee.create!(
        full_name: 'Vishal Gupta',
        job_title: 'Engineer',
        country: 'India',
        salary: 100_000,
        email: 'vishal@example.com',
        department: 'Engineering',
        currency: 'INR'
      )
      Employee.create!(
        full_name: 'Neha Gupta',
        job_title: 'Manager',
        country: 'India',
        salary: 120_000,
        email: 'neha@example.com',
        department: 'Operations',
        currency: 'INR'
      )

      get '/api/v1/employees'

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body['employees'].size).to eq(2)
      expect(body['employees'].map { |employee| employee['full_name'] }).to contain_exactly('Vishal Gupta', 'Neha Gupta')
      expect(body['meta']['total_count']).to eq(2)
      expect(body['meta']['page']).to eq(1)
      expect(body['meta']['per_page']).to eq(25)
      expect(body['meta']['total_pages']).to eq(1)
    end

    it 'returns paginated employees with meta when page and per_page are set' do
      5.times do |i|
        Employee.create!(
          full_name: "Person #{i}",
          job_title: 'Engineer',
          country: 'India',
          salary: 50_000 + i,
          email: "person#{i}@example.com",
          department: 'Engineering',
          currency: 'INR'
        )
      end

      get '/api/v1/employees', params: { page: 1, per_page: 2 }

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body['employees'].size).to eq(2)
      expect(body['meta']['page']).to eq(1)
      expect(body['meta']['per_page']).to eq(2)
      expect(body['meta']['total_count']).to eq(5)
      expect(body['meta']['total_pages']).to eq(3)
    end

    it 'filters employees when search matches full name, job title, or country' do
      Employee.create!(
        full_name: 'FilterAlpha One',
        job_title: 'Engineer',
        country: 'India',
        salary: 60_000,
        email: 'filter1@example.com',
        department: 'Engineering',
        currency: 'INR'
      )
      Employee.create!(
        full_name: 'Other Person',
        job_title: 'FilterAlpha Role',
        country: 'USA',
        salary: 70_000,
        email: 'filter2@example.com',
        department: 'Sales',
        currency: 'USD'
      )
      Employee.create!(
        full_name: 'Third',
        job_title: 'Analyst',
        country: 'FilterAlpha Land',
        salary: 80_000,
        email: 'filter3@example.com',
        department: 'Finance',
        currency: 'USD'
      )

      get '/api/v1/employees', params: { search: 'filteralpha', per_page: 10 }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body['meta']['total_count']).to eq(3)
      expect(body['employees'].map { |e| e['full_name'] }).to contain_exactly(
        'FilterAlpha One',
        'Other Person',
        'Third'
      )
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
            salary: 95_000,
            email: 'asha@example.com',
            department: 'Engineering',
            currency: 'INR'
          }
        }
      end.to change(Employee, :count).by(1)

      expect(response).to have_http_status(:created)

      body = JSON.parse(response.body)
      expect(body['full_name']).to eq('Asha Sharma')
      expect(body['job_title']).to eq('Engineer')
      expect(body['country']).to eq('India')
      expect(body['salary'].to_f).to eq(95_000.0)
      expect(body['email']).to eq('asha@example.com')
      expect(body['department']).to eq('Engineering')
      expect(body['currency']).to eq('INR')
    end

    it 'returns 422 with errors array when params are invalid' do
      expect do
        post '/api/v1/employees', params: {
          employee: {
            full_name: '',
            job_title: 'Engineer',
            country: 'India',
            salary: 0,
            email: 'not-an-email',
            department: '',
            currency: 'us'
          }
        }
      end.not_to change(Employee, :count)

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body['errors']).to be_an(Array)
      expect(body['errors']).to include(match(/full name/i))
      expect(body['errors']).to include(match(/salary/i))
      expect(body['errors']).to include(match(/currency/i))
    end
  end

  describe 'GET /api/v1/employees/:id' do
    it 'returns the requested employee' do
      employee = Employee.create!(
        full_name: 'Riya Patel',
        job_title: 'Designer',
        country: 'India',
        salary: 88_000,
        email: 'riya@example.com',
        department: 'Design',
        currency: 'INR'
      )

      get "/api/v1/employees/#{employee.id}"

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body['id']).to eq(employee.id)
      expect(body['full_name']).to eq('Riya Patel')
      expect(body['job_title']).to eq('Designer')
      expect(body['country']).to eq('India')
      expect(body['salary'].to_f).to eq(88_000.0)
      expect(body['email']).to eq('riya@example.com')
      expect(body['department']).to eq('Design')
      expect(body['currency']).to eq('INR')
    end

    it 'returns 404 with an error message when the employee does not exist' do
      get '/api/v1/employees/999999'

      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body)
      expect(body['error']).to be_a(String)
      expect(body['error']).to match(/not found/i)
    end
  end

  describe 'PUT /api/v1/employees/:id' do
    it 'updates the employee with valid params' do
      employee = Employee.create!(
        full_name: 'Karan Singh',
        job_title: 'Engineer',
        country: 'India',
        salary: 90_000,
        email: 'karan@example.com',
        department: 'Engineering',
        currency: 'INR'
      )

      put "/api/v1/employees/#{employee.id}", params: {
        employee: {
          job_title: 'Lead Engineer',
          salary: 110_000,
          department: 'Platform Engineering',
          currency: 'USD'
        }
      }

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body['job_title']).to eq('Lead Engineer')
      expect(body['salary'].to_f).to eq(110_000.0)
      expect(body['department']).to eq('Platform Engineering')
      expect(body['currency']).to eq('USD')

      employee.reload
      expect(employee.job_title).to eq('Lead Engineer')
      expect(employee.salary.to_f).to eq(110_000.0)
      expect(employee.department).to eq('Platform Engineering')
      expect(employee.currency).to eq('USD')
    end

    it 'returns 422 with errors array when update params are invalid' do
      employee = Employee.create!(
        full_name: 'Karan Singh',
        job_title: 'Engineer',
        country: 'India',
        salary: 90_000,
        email: 'karan@example.com',
        department: 'Engineering',
        currency: 'INR'
      )

      put "/api/v1/employees/#{employee.id}", params: {
        employee: { salary: -100 }
      }

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body['errors']).to be_an(Array)
      expect(body['errors']).to include(match(/salary/i))

      employee.reload
      expect(employee.salary.to_f).to eq(90_000.0)
    end
  end

  describe 'currency validation through the API' do
    it 'returns 422 when currency is missing on create' do
      post '/api/v1/employees', params: {
        employee: {
          full_name: 'No Currency',
          job_title: 'Engineer',
          country: 'India',
          salary: 95_000,
          email: 'no.currency@example.com',
          department: 'Engineering'
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body['errors']).to include(match(/currency/i))
      expect(body['errors']).to include(match(/blank/i))
    end

    it 'returns 422 when currency is malformed on create (lowercase, wrong length)' do
      post '/api/v1/employees', params: {
        employee: {
          full_name: 'Bad Currency',
          job_title: 'Engineer',
          country: 'India',
          salary: 95_000,
          email: 'bad.currency@example.com',
          department: 'Engineering',
          currency: 'usdx'
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body['errors']).to include(match(/currency.*3-letter ISO/i))
    end

    it 'returns 422 when currency is malformed on update and leaves the record unchanged' do
      employee = Employee.create!(
        full_name: 'Existing',
        job_title: 'Engineer',
        country: 'India',
        salary: 95_000,
        email: 'existing@example.com',
        department: 'Engineering',
        currency: 'INR'
      )

      put "/api/v1/employees/#{employee.id}", params: {
        employee: { currency: 'inr' }
      }

      expect(response).to have_http_status(:unprocessable_content)
      body = JSON.parse(response.body)
      expect(body['errors']).to include(match(/currency.*3-letter ISO/i))

      expect(employee.reload.currency).to eq('INR')
    end
  end

  describe 'DELETE /api/v1/employees/:id' do
    it 'deletes the employee' do
      employee = Employee.create!(
        full_name: 'Meera Joshi',
        job_title: 'Analyst',
        country: 'India',
        salary: 75_000,
        email: 'meera@example.com',
        department: 'Finance',
        currency: 'INR'
      )

      expect do
        delete "/api/v1/employees/#{employee.id}"
      end.to change(Employee, :count).by(-1)

      expect(response).to have_http_status(:no_content)
      expect(Employee.exists?(employee.id)).to be(false)
    end
  end
end
