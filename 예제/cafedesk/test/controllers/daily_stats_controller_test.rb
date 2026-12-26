require "test_helper"

class DailyStatsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test "관리자가 다시 집계를 맡긴다" do
    sign_in_as users(:manager)

    assert_enqueued_with job: DailyStatJob, args: [ Date.new(2026, 12, 1) ] do
      post daily_stats_url, params: { date: "2026-12-01" }
    end
    assert_redirected_to daily_stats_url
  end

  test "날짜가 아니면 맡기지 않는다" do
    sign_in_as users(:manager)

    assert_no_enqueued_jobs { post daily_stats_url, params: { date: "어제" } }
    assert_redirected_to daily_stats_url
  end

  test "바리스타는 보기만 한다" do
    sign_in_as users(:minji)
    get daily_stats_url
    assert_select "tbody tr", 1

    post daily_stats_url, params: { date: "2026-12-01" }
    assert_response :forbidden
  end
end
