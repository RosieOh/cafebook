class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.integer :external_id, null: false
      t.references :category, null: false, foreign_key: true, index: false
      t.references :barista, foreign_key: true
      t.datetime :ordered_at, null: false
      t.integer :wait_sec, null: false, default: 0
      t.integer :make_sec, null: false, default: 0
      t.string :result, null: false

      t.timestamps
    end
    add_index :orders, :external_id, unique: true
    add_index :orders, [ :category_id, :ordered_at ]
    add_index :orders, :ordered_at
  end
end
