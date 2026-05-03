# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_03_220000) do
  create_table "employees", force: :cascade do |t|
    t.string "country"
    t.datetime "created_at", null: false
    t.string "currency", limit: 3
    t.string "department"
    t.string "email"
    t.string "full_name"
    t.string "job_title"
    t.decimal "salary"
    t.datetime "updated_at", null: false
    t.index "LOWER(email)", name: "index_employees_on_lower_email", unique: true
    t.index ["country"], name: "index_employees_on_country"
    t.index ["job_title", "country"], name: "index_employees_on_job_title_and_country"
  end
end
