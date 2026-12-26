require "test_helper"

class Api::V1::OrdersControllerTest < ActionDispatch::IntegrationTest
  test "토큰이 없거나 폐기됐으면 401" do
    get api_v1_orders_url
    assert_response :unauthorized

    get api_v1_orders_url, headers: token("revoked-token")
    assert_response :unauthorized
  end

  test "정해 둔 칸만 내보낸다" do
    get api_v1_order_url(orders(:served)), headers: token

    assert_response :success
    assert_equal %w[ barista category external_id id make_sec ordered_at result wait_sec ], response.parsed_body.keys.sort
    assert_equal "2026-12-01T09:01:10+09:00", response.parsed_body["ordered_at"]
  end

  test "다음 쪽을 이어서 읽는다" do
    get api_v1_orders_url, params: { limit: 1 }, headers: token
    first = response.parsed_body

    get api_v1_orders_url, params: { limit: 1, before: first["next_before"] }, headers: token
    second = response.parsed_body

    assert_equal [ 9001, 9002 ], [ first, second ].flat_map { |page| page["orders"].pluck("external_id") }.sort
    assert_nil second["next_before"]
  end

  test "다른 매장 주문은 404" do
    get api_v1_order_url(orders(:busan)), headers: token

    assert_response :not_found
    assert_equal "not_found", response.parsed_body.dig("error", "code")
  end

  private
    def token(plain = "test-token")
      { "Authorization" => "Bearer #{plain}" }
    end
end
