class DailyStat < ApplicationRecord
  belongs_to :category

  # 하루치 주문을 분류별로 다시 센다. 몇 번을 불러도 결과가 같다
  def self.rebuild(date)
    rows = Order.on(date).group(:category_id).pluck(
      :category_id,
      Arel.sql("COUNT(*)"),
      Arel.sql("SUM(CASE WHEN result = 'cancelled' THEN 1 ELSE 0 END)"),
      Arel.sql("SUM(make_sec)")
    )
    return 0 if rows.empty?

    stats = rows.map do |category_id, total, cancelled, make_sec|
      { category_id: category_id, date: date, total: total, cancelled: cancelled, make_sec: make_sec }
    end
    upsert_all(stats, unique_by: %i[ category_id date ])
    stats.size
  end
end
