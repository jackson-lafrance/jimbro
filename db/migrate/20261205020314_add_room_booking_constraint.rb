class AddRoomBookingConstraint < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :room_bookings, "ends_at > starts_at", name: "room_bookings_valid_interval"
  end
end
