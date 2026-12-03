class AddUniqueToAdminEmail < ActiveRecord::Migration[8.1]
  def change
    add_index :admins, :email, unique: true
  end
end
