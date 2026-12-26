require "test_helper"

class DailyStatJobTest < ActiveJob::TestCase
  test "그날의 분류별 집계를 만든다" do
    DailyStatJob.perform_now(Date.new(2026, 12, 1))

    assert_equal 2, DailyStat.where(date: "2026-12-01").count
  end
end
