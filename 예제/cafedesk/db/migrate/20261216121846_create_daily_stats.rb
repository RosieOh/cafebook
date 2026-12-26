class CreateDailyStats < ActiveRecord::Migration[8.1]
  def change
    create_table :daily_stats do |t|
      t.references :category, null: false, foreign_key: true, index: false
      t.date :date, null: false
      t.integer :total, null: false, default: 0
      t.integer :cancelled, null: false, default: 0
      t.integer :make_sec, null: false, default: 0

      t.timestamps
    end
    add_index :daily_stats, [ :category_id, :date ], unique: true
  end
end
