require "test_helper"

class Orders::MemosControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:minji) }

  test "저장하면 화면 조각 세 개를 돌려준다" do
    assert_difference -> { orders(:served).memos.count }, 1 do
      post order_memos_url(orders(:served)), params: { memo: { title: "시럽 빼기" } }, as: :turbo_stream
    end

    assert_turbo_stream action: "append", target: "memos"
    assert_turbo_stream action: "replace", target: "new_memo"
    assert_turbo_stream action: "update", target: "memo_status"
  end

  test "Turbo가 없어도 주문 화면으로 돌아간다" do
    post order_memos_url(orders(:served)), params: { memo: { title: "시럽 빼기" } }

    assert_redirected_to order_url(orders(:served))
  end

  test "제목이 비면 422" do
    post order_memos_url(orders(:served)), params: { memo: { title: "" } }, as: :turbo_stream

    assert_response :unprocessable_content
  end

  test "다른 매장 주문에는 남길 수 없다" do
    post order_memos_url(orders(:busan)), params: { memo: { title: "엿보기" } }

    assert_response :not_found
  end
end
