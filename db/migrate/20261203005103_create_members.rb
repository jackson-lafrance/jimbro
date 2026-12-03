class CreateMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :members do |t|
      t.string :email, null: false, index: { unique: true }
      t.string :password_digest, null: false
      t.string :name, null: false
      t.date :dob, null: false
      t.string :gender
      t.string :phone
      t.decimal :height
      t.decimal :weight

      t.timestamps
    end
  end
end
