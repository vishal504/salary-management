class Employee < ApplicationRecord
  validates :full_name, presence: true
  validates :country, presence: true
end
