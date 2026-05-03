class AddCurrencyToEmployees < ActiveRecord::Migration[8.1]
  def change
    add_column :employees, :currency, :string, limit: 3
  end
end
