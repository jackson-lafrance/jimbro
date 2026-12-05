class CreateSessionAttendances < ActiveRecord::Migration[8.1]
  def change
    create_table :session_attendances do |t|
      t.references :sessions, null: false, foreign_key: true
      t.references :members, null: false, foreign_key: true

      t.timestamps
    end
  end
end
