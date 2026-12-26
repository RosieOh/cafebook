require "application_system_test_case"

class OrderMemosTest < ApplicationSystemTestCase
  setup do
    visit new_session_url
    fill_in "이메일", with: "minji@example.com"
    fill_in "비밀번호", with: "password-123"
    click_button "로그인"
    assert_selector "h1", text: "서울점 현황"
  end

  test "주문 화면에서 메모를 남기면 페이지를 옮기지 않고 목록에 붙는다" do
    visit order_url(orders(:served))
    fill_in "제목", with: "시럽 빼 달라고 하심"
    click_button "메모 남기기"

    assert_selector "#memos .memo", text: "시럽 빼 달라고 하심"
    assert_selector "#memo_status", text: "모두 1개예요"
    assert_field "제목", with: "", focused: true
  end

  test "제목을 비우면 이유를 알리고 커서를 제목에 둔다" do
    visit order_url(orders(:served))
    click_button "메모 남기기"

    assert_selector ".errors", text: "제목: 입력해 주세요"
    assert_field "제목", focused: true
  end

  test "목록에서 자리를 옮기지 않고 메모를 고친다" do
    visit memos_url
    within("#memo_#{memos(:coupon).id}") { click_link "고치기" }
    fill_in "제목", with: "쿠폰 드림"
    assert_text "45자 더 쓸 수 있어요"
    click_button "저장"

    assert_selector "h1", text: "메모"
    assert_selector ".memo", text: "쿠폰 드림"
    assert_current_path memos_path
  end
end
