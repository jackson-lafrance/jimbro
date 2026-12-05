class RequireSessionCapacity < ActiveRecord::Migration[8.1]
  def change
    change_column_null :sessions, :capacity, false
  end
end
