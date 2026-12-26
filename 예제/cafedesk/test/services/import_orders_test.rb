require "test_helper"

class ImportOrdersTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  test "주문을 넣고 그날 집계를 맡긴다" do
    result = nil

    assert_difference "Order.count", 10 do
      assert_enqueued_with job: DailyStatJob, args: [ Date.new(2026, 12, 1) ] do
        result = import("orders.csv")
      end
    end
    assert_equal [ 10, 0 ], [ result.imported, result.skipped ]
  end

  test "같은 파일을 또 넣으면 건너뛴다" do
    import("orders.csv")

    result = import("orders.csv")

    assert_equal [ 0, 10 ], [ result.imported, result.skipped ]
  end

  test "한 줄이 틀리면 모두 되돌리고 집계도 맡기지 않는다" do
    assert_no_difference [ "Order.count", "Barista.count" ] do
      assert_no_enqueued_jobs do
        error = assert_raises(ImportOrders::InvalidRow) { import("orders_broken.csv") }
        assert_match(/\A12번째 줄: .*대기 시간: 숫자를 넣어 주세요/, error.message)
      end
    end
  end

  private
    def import(name)
      ImportOrders.call(shop: shops(:seoul), csv: file_fixture(name).read)
    end
end
