class RequireMemoTitle < ActiveRecord::Migration[8.1]
  def up
    execute "UPDATE memos SET title = '(제목 없음)' WHERE title IS NULL"
    change_column_null :memos, :title, false
  end

  def down
    change_column_null :memos, :title, true
  end
end
