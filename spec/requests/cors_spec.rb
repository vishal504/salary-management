require 'rails_helper'

RSpec.describe 'CORS', type: :request do
  it 'allows requests from frontend origin' do
    get '/up', headers: { 'Origin' => 'http://localhost:5173' }

    expect(response.headers['Access-Control-Allow-Origin']).to eq('http://localhost:5173')
  end
end
