class AddConstraintsToTheKids < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :availability_windows, "ends_at > starts_at", name: "availability_windows_valid_interval"
    add_check_constraint :rooms, "capacity > 0", name: "rooms_positive_capacity"
    add_check_constraint :sessions, "capacity > 0", name: "sessions_positive_capacity"
  end
end
