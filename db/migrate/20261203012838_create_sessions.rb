class CreateSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :sessions do |t|
      t.integer :capacity
      t.string :type
      t.string :name
      t.references :admin, null: false, foreign_key: true

      t.timestamps
    end
  end
end
