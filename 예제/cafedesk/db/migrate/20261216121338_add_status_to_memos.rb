class AddStatusToMemos < ActiveRecord::Migration[8.1]
  def change
    add_column :memos, :status, :string, null: false, default: "waiting"
    add_column :memos, :done_at, :datetime
  end
end
