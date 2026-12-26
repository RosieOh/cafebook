require "test_helper"

class DailyStatTest < ActiveSupport::TestCase
  test "두 번 집계해도 줄이 늘지 않는다" do
    date = Date.new(2026, 12, 1)

    assert_difference -> { DailyStat.count }, 2 do
      2.times { DailyStat.rebuild(date) }
    end

    stat = DailyStat.find_by!(category: categories(:coffee), date: date)
    assert_equal [ 2, 1, 185 ], [ stat.total, stat.cancelled, stat.make_sec ]
  end
end
