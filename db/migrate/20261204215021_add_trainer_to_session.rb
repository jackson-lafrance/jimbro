class AddTrainerToSession < ActiveRecord::Migration[8.1]
  def change
    add_reference :trainers, :session, index: true, foreign_key: true
  end
end
