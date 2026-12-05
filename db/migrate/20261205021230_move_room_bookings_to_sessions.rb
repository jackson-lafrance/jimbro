class MoveRoomBookingsToSessions < ActiveRecord::Migration[8.1]
  def up
    add_reference :sessions, :room, foreign_key: true
    add_column :sessions, :starts_at, :datetime
    add_column :sessions, :ends_at, :datetime

    execute <<~SQL
      UPDATE sessions
      SET room_id = room_bookings.room_id,
          starts_at = room_bookings.starts_at,
          ends_at = room_bookings.ends_at
      FROM room_bookings
      WHERE room_bookings.session_id = sessions.id
    SQL

    change_column_null :sessions, :room_id, false
    change_column_null :sessions, :starts_at, false
    change_column_null :sessions, :ends_at, false
    add_check_constraint :sessions, "ends_at > starts_at", name: "sessions_valid_interval"

    drop_table :room_bookings
  end

  def down
    create_table :room_bookings do |t|
      t.datetime :starts_at
      t.datetime :ends_at
      t.references :room, null: false, foreign_key: true
      t.references :session, null: false, foreign_key: true, index: { unique: true }
      t.timestamps
      t.check_constraint "ends_at > starts_at", name: "room_bookings_valid_interval"
    end

    execute <<~SQL
      INSERT INTO room_bookings (room_id, session_id, starts_at, ends_at, created_at, updated_at)
      SELECT room_id, id, starts_at, ends_at, created_at, updated_at
      FROM sessions
    SQL

    remove_check_constraint :sessions, name: "sessions_valid_interval"
    remove_column :sessions, :ends_at
    remove_column :sessions, :starts_at
    remove_reference :sessions, :room, foreign_key: true
  end
end
