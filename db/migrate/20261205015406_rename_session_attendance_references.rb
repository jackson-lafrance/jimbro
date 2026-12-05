class RenameSessionAttendanceReferences < ActiveRecord::Migration[8.1]
  def change
    rename_column :session_attendances, :sessions_id, :session_id
    rename_column :session_attendances, :members_id, :member_id
  end
end
