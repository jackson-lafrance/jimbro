class CreateTrainers < ActiveRecord::Migration[8.1]
  def change
    create_table :trainers do |t|
      t.string :email, null: false, index: { unique: true }
      t.string :password_digest
      t.string :name

      t.timestamps
    end
  end
end
