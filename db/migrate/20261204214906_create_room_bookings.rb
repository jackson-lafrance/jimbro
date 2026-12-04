class CreateRoomBookings < ActiveRecord::Migration[8.1]
  def change
    create_table :room_bookings do |t|
      t.datetime :starts_at
      t.datetime :ends_at
      t.references :room, null: false, foreign_key: true
      t.references :session, null: false, foreign_key: true

      t.timestamps
    end
  end
end
