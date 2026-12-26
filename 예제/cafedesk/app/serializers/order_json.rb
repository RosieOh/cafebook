# API로 내보낼 칸을 하나씩 적는다. 표에 칸이 늘어도 응답은 그대로다
module OrderJson
  def self.render(order)
    {
      id: order.id,
      external_id: order.external_id,
      category: order.category.name,
      barista: order.barista&.name,
      ordered_at: order.ordered_at.iso8601,
      wait_sec: order.wait_sec,
      make_sec: order.make_sec,
      result: order.result
    }
  end
end
