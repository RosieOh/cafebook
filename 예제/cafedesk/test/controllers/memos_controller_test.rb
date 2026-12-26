require "test_helper"

class MemosControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:minji) }

  test "내 메모만 보인다" do
    get memos_url

    assert_select "h3", text: /쿠폰 챙겨 드리기/
    assert_select "h3", text: /교대 시간 변경/, count: 0
  end

  test "메모를 만들면 그 메모로 간다" do
    assert_difference -> { users(:minji).memos.count }, 1 do
      post memos_url, params: { memo: { title: "시럽 빼기", status: "waiting" } }
    end

    assert_redirected_to memo_url(Memo.last)
    follow_redirect!
    assert_select ".flash", "메모를 저장했어요."
  end

  test "제목이 비면 422와 이유를 보여 준다" do
    assert_no_difference "Memo.count" do
      post memos_url, params: { memo: { title: "" } }
    end

    assert_response :unprocessable_content
    assert_select ".errors li", "제목: 입력해 주세요"
  end

  test "memo 묶음이 없으면 400" do
    post memos_url, params: { title: "시럽 빼기" }

    assert_response :bad_request
  end

  test "허락하지 않은 칸은 무시한다" do
    patch memo_url(memos(:coupon)), params: { memo: { title: "시럽 빼기", user_id: users(:manager).id } }
    assert_equal users(:minji), memos(:coupon).reload.user
  end

  test "남의 메모는 없는 것처럼 404" do
    get memo_url(memos(:shift))

    assert_response :not_found
  end

  test "메모를 지운다" do
    assert_difference "Memo.count", -1 do
      delete memo_url(memos(:coupon))
    end

    assert_redirected_to memos_url
  end
end
