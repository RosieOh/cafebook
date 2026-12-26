require "test_helper"

class DashboardsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:minji) }

  test "분류별 집계와 나중에 채울 키오스크 서버 자리가 있다" do
    get root_url

    assert_select "tbody tr", 3
    assert_select "turbo-frame#kiosk_status[src='#{kiosk_status_path}'][loading=lazy]"
  end

  test "기본 설정이 빠진 매장에는 경고를 띄운다" do
    get root_url
    assert_select ".errors", /기본 설정이 빠져/

    DefaultSettings.apply(shops(:seoul))
    get root_url
    assert_select ".errors", count: 0
  end

  test "키오스크 서버가 꺼져 있어도 화면은 산다" do
    get kiosk_status_url

    assert_response :success
    assert_select ".errors", /확인할 수 없어요/
  end
end
