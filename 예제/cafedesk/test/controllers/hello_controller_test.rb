require "test_helper"

class HelloControllerTest < ActionDispatch::IntegrationTest
  test "로그인하지 않아도 이름을 불러 준다" do
    get hello_url, params: { name: "민지" }

    assert_response :success
    assert_select "h1", "안녕하세요, 민지 님"
  end
end
