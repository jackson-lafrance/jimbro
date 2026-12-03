class RenameTypeOnSession < ActiveRecord::Migration[8.1]
  def change
    rename_column :sessions, :type, :genre
  end
end
