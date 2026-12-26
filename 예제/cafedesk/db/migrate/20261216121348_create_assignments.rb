class CreateAssignments < ActiveRecord::Migration[8.1]
  def change
    create_table :assignments do |t|
      t.references :category, null: false, foreign_key: true
      t.references :barista, null: false, foreign_key: true

      t.timestamps
    end
    add_index :assignments, [ :category_id, :barista_id ], unique: true
  end
end
