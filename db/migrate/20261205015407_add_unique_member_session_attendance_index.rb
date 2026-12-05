class AddUniqueMemberSessionAttendanceIndex < ActiveRecord::Migration[8.1]
  def change
    add_index :session_attendances, [ :member_id, :session_id ], unique: true
  end
end
