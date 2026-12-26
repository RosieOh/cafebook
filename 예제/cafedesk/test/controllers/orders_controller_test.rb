require "test_helper"

class OrdersControllerTest < ActionDispatch::IntegrationTest
  test "로그인하지 않으면 로그인 화면으로 보낸다" do
    get orders_url

    assert_redirected_to new_session_url
  end

  test "우리 매장 주문만 보인다" do
    sign_in_as users(:minji)
    get orders_url

    assert_select "tbody tr", 2
  end

  test "결과로 거른다" do
    sign_in_as users(:minji)
    get orders_url, params: { result: "cancelled" }

    assert_select "tbody tr", 1
  end

  test "주문이 늘어도 쿼리 수는 그대로다" do
    sign_in_as users(:minji)
    get orders_url
    before = count_queries { get orders_url }

    5.times do |n|
      barista = baristas(:minji).shop.baristas.create!(name: "barista#{n}")
      Order.create!(external_id: 9100 + n, category: categories(:blended), barista: barista,
                   ordered_at: Time.current, wait_sec: 1, make_sec: 10, result: "served")
    end

    assert_equal before, count_queries { get orders_url }
  end

  private
    def count_queries(&block)
      capture_sql(&block).size
    end

    def capture_sql
      queries = []
      callback = ->(event) { queries << event.payload[:sql] unless event.payload[:name] == "SCHEMA" }
      ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { yield }
      queries
    end
end
