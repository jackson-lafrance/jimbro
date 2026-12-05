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

ActiveRecord::Schema[8.1].define(version: 2026_12_05_020421) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "admins", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admins_on_email", unique: true
  end

  create_table "availability_windows", force: :cascade do |t|
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.bigint "trainer_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["trainer_id"], name: "index_availability_windows_on_trainer_id"
    t.check_constraint "ends_at > starts_at", name: "availability_windows_valid_interval"
  end

  create_table "members", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "name", null: false
    t.date "dob", null: false
    t.string "gender"
    t.string "phone"
    t.decimal "height"
    t.decimal "weight"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_members_on_email", unique: true
  end

  create_table "room_bookings", force: :cascade do |t|
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.bigint "room_id", null: false
    t.bigint "session_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["room_id"], name: "index_room_bookings_on_room_id"
    t.index ["session_id"], name: "index_room_bookings_on_session_id", unique: true
    t.check_constraint "ends_at > starts_at", name: "room_bookings_valid_interval"
  end

  create_table "rooms", force: :cascade do |t|
    t.string "name", null: false
    t.integer "capacity", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_rooms_on_name", unique: true
    t.check_constraint "capacity > 0", name: "rooms_positive_capacity"
  end

  create_table "session_attendances", force: :cascade do |t|
    t.bigint "session_id", null: false
    t.bigint "member_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["member_id", "session_id"], name: "index_session_attendances_on_member_id_and_session_id", unique: true
    t.index ["member_id"], name: "index_session_attendances_on_member_id"
    t.index ["session_id"], name: "index_session_attendances_on_session_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "capacity", null: false
    t.string "genre", null: false
    t.string "name"
    t.bigint "admin_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "trainer_id", null: false
    t.index ["admin_id"], name: "index_sessions_on_admin_id"
    t.index ["trainer_id"], name: "index_sessions_on_trainer_id"
    t.check_constraint "capacity > 0", name: "sessions_positive_capacity"
    t.check_constraint "genre::text = ANY (ARRAY['personal'::character varying, 'group'::character varying]::text[])", name: "sessions_valid_genre"
  end

  create_table "trainers", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_trainers_on_email", unique: true
  end

  add_foreign_key "availability_windows", "trainers"
  add_foreign_key "room_bookings", "rooms"
  add_foreign_key "room_bookings", "sessions"
  add_foreign_key "session_attendances", "members"
  add_foreign_key "session_attendances", "sessions"
  add_foreign_key "sessions", "admins"
  add_foreign_key "sessions", "trainers"
end
