class FixTheNullBoys < ActiveRecord::Migration[8.1]
  def change
    change_column_null :admins, :email, false
    change_column_null :trainers, :password_digest, false
    change_column_null :availability_windows, :starts_at, false
    change_column_null :availability_windows, :ends_at, false
    change_column_null :rooms, :capacity, false
  end
end
