require "test_helper"

class CategoryReportTest < ActiveSupport::TestCase
  test "주문이 없는 분류도 0으로 나온다" do
    rows = CategoryReport.new(shops(:seoul)).rows.index_by(&:label)

    assert_equal [ 2, 1, 50.0 ], rows["커피"].then { [ it.total, it.cancelled, it.cancel_rate ] }
    assert_equal [ 0, 0, 0.0 ], rows["블렌디드"].then { [ it.total, it.cancelled, it.cancel_rate ] }
  end
end
