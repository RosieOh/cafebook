class AddOrderToMemos < ActiveRecord::Migration[8.1]
  def change
    add_reference :memos, :order, foreign_key: true
  end
end
