require "test_helper"

class ShopsControllerTest < ActionDispatch::IntegrationTest
  test "전체 관리자가 매장을 만든다" do
    sign_in_as users(:admin)

    assert_difference -> { Shop.count } => 1, -> { Setting.count } => 3 do
      post shops_url, params: { shop: { name: "대전점", code: "daejeon" } }
    end
    assert_redirected_to root_url
  end

  test "매장 관리자는 매장을 만들 수 없다" do
    sign_in_as users(:manager)
    post shops_url, params: { shop: { name: "대전점", code: "daejeon" } }

    assert_response :forbidden
  end
end
