class AddNotNullToRoomName < ActiveRecord::Migration[8.1]
  def change
    change_column_null :rooms, :name, false
  end
end
