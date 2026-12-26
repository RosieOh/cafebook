module Orderstat
  # 주문 한 건. 보고서에 필요한 값만 담고, 만든 뒤에는 바뀌지 않는다.
  Order = Data.define(:category, :make_sec, :served) do
    def served? = served
  end
end
