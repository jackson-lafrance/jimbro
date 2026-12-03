class RestrictSessionGenre < ActiveRecord::Migration[8.1]
  def change
    change_column_null :sessions, :genre, false
    add_check_constraint :sessions, "genre IN ('personal', 'group')", name: "sessions_valid_genre"
  end
end
