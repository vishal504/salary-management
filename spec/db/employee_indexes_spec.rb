require 'rails_helper'

RSpec.describe 'employees table indexes' do
  it 'indexes country and job_title with country for query patterns' do
    indexes = ActiveRecord::Base.connection.indexes('employees')
    columns_by_index = indexes.to_h { |idx| [idx.name, idx.columns] }

    expect(columns_by_index.values).to include(['country'])

    composite = columns_by_index.values.find { |cols| cols == %w[job_title country] }
    expect(composite).to eq(%w[job_title country])
  end
end
