class AddUserToMemos < ActiveRecord::Migration[8.1]
  def change
    add_reference :memos, :user, foreign_key: true
  end
end
