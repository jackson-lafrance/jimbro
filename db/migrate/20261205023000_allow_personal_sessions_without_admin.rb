class AllowPersonalSessionsWithoutAdmin < ActiveRecord::Migration[8.1]
  def change
    change_column_null :sessions, :admin_id, true
    add_check_constraint :sessions,
      "genre != 'group' OR admin_id IS NOT NULL",
      name: "sessions_group_requires_admin"
  end
end
