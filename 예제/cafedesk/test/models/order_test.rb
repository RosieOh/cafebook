require "test_helper"

class OrderTest < ActiveSupport::TestCase
  test "완성한 주문에는 바리스타가 있어야 한다" do
    order = orders(:served)
    order.barista = nil

    assert_not order.valid?
    assert order.errors.of_kind?(:barista, :blank)
  end

  test "날짜는 서울 시간으로 자른다" do
    early = orders(:served)
    early.update!(ordered_at: Time.zone.parse("2026-12-02 08:30"))

    assert_not_includes Order.on(Date.new(2026, 12, 1)), early
    assert_includes Order.on(Date.new(2026, 12, 2)), early
  end

  test "주문을 지워도 메모는 남는다" do
    memo = memos(:coupon)

    orders(:cancelled).destroy!

    assert_nil memo.reload.order_id
  end

  test "주문이 있는 분류는 지울 수 없다" do
    assert_not categories(:coffee).destroy
    assert Category.exists?(categories(:coffee).id)
  end
end
