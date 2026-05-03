class AddEmailAndDepartmentToEmployees < ActiveRecord::Migration[8.1]
  def change
    add_column :employees, :email, :string
    add_column :employees, :department, :string

    add_index :employees, 'LOWER(email)',
              unique: true,
              name: 'index_employees_on_lower_email'
  end
end
