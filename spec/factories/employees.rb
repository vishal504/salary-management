FactoryBot.define do
  factory :employee do
    sequence(:email) { |n| "employee#{n}@example.com" }
    full_name { 'Test Employee' }
    job_title { 'Engineer' }
    country { 'India' }
    salary { 100_000 }
    department { 'Engineering' }
    currency { 'INR' }
  end
end
