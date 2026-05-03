class AddIndexesToEmployees < ActiveRecord::Migration[8.1]
  def change
    add_index :employees, :country
    add_index :employees, %i[job_title country]
  end
end
