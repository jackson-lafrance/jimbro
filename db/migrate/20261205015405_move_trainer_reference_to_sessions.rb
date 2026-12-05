class MoveTrainerReferenceToSessions < ActiveRecord::Migration[8.1]
  def change
    add_reference :sessions, :trainer, null: false, foreign_key: true
    remove_reference :trainers, :session, foreign_key: true
  end
end
