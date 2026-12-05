class MakeTrainerAndSessionNameNotNull < ActiveRecord::Migration[8.1]
  def change
    change_column_null :trainers, :name, false
    change_column_null :sessions, :name, false
  end
end
