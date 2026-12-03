class CreateAvailabilityWindows < ActiveRecord::Migration[8.1]
  def change
    create_table :availability_windows do |t|
      t.datetime :starts_at
      t.datetime :ends_at
      t.references :trainer, null: false, foreign_key: true

      t.timestamps
    end
  end
end
