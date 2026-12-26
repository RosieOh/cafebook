class CreateBaristas < ActiveRecord::Migration[8.1]
  def change
    create_table :baristas do |t|
      t.references :shop, null: false, foreign_key: true
      t.string :name, null: false

      t.timestamps
    end
    add_index :baristas, [ :shop_id, :name ], unique: true
  end
end
