class CreateSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :settings do |t|
      t.references :shop, null: false, foreign_key: true, index: false
      t.string :key, null: false
      t.string :value, null: false

      t.timestamps
    end
    add_index :settings, [ :shop_id, :key ], unique: true
  end
end
