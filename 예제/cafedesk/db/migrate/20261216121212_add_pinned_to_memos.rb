class AddPinnedToMemos < ActiveRecord::Migration[8.1]
  def change
    add_column :memos, :pinned, :boolean, null: false, default: false
    add_index :memos, [ :pinned, :created_at ]
  end
end
