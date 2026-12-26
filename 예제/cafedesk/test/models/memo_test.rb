require "test_helper"

class MemoTest < ActiveSupport::TestCase
  test "제목이 없으면 저장하지 않는다" do
    memo = Memo.new(title: " ")

    assert_not memo.save
    assert_equal [ "제목: 입력해 주세요" ], memo.errors.full_messages
  end

  test "제목의 앞뒤와 중간 공백을 정리한다" do
    assert_equal "두유로 변경", Memo.new(title: "  두유로   변경 ").title
  end

  test "처리하면 시각을 남기고, 되돌리면 지운다" do
    memo = memos(:coupon)

    freeze_time do
      memo.done!
      assert_equal Time.current, memo.done_at
    end

    memo.waiting!
    assert_nil memo.done_at
  end

  test "고정한 메모가 먼저 나온다" do
    assert_equal memos(:shift), Memo.pinned_first.first
  end
end
