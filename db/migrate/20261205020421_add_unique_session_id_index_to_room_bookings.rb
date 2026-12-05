class AddUniqueSessionIdIndexToRoomBookings < ActiveRecord::Migration[8.1]
  def change
    remove_index :room_bookings, :session_id
    add_index :room_bookings, :session_id, unique: true
  end
end
