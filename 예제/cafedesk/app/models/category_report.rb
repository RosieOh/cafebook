# 매장의 분류별 주문 집계. 표가 없는 평범한 Ruby 클래스(PORO)다
class CategoryReport
  Row = Data.define(:label, :total, :cancelled, :make_sec, :average_wait) do
    def cancel_rate
      total.zero? ? 0.0 : (cancelled * 100.0 / total).round(1)
    end
  end

  def initialize(shop)
    @shop = shop
  end

  def rows
    @shop.categories.left_joins(:orders).group("categories.id").order("categories.label").pluck(
      "categories.label",
      Arel.sql("COUNT(orders.id)"),
      Arel.sql("COUNT(CASE WHEN orders.result = 'cancelled' THEN 1 END)"),
      Arel.sql("COALESCE(SUM(orders.make_sec), 0)"),
      Arel.sql("COALESCE(AVG(orders.wait_sec), 0)")
    ).map { |label, total, cancelled, make, wait| Row.new(label, total, cancelled, make, wait.to_f.round(1)) }
  end
end
