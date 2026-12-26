require_relative "test_helper"

class TestReport < Minitest::Test
  def order(category, make_sec, served: true)
    Orderstat::Order.new(category:, make_sec:, served:)
  end

  def lines_for(*orders)
    report = Orderstat::Report.new
    orders.each { |item| report.add(item) }
    report.lines
  end

  def test_분류_이름_순서로_쓰고_합계를_붙인다
    lines = lines_for(order("coffee", 100), order("bakery", 60), order("coffee", 0, served: false))

    assert_equal [
      "bakery 전체=1 완성=1 취소율=0.0% 평균제조=60초",
      "coffee 전체=2 완성=1 취소율=50.0% 평균제조=100초",
      "합계 전체=3 완성=2 취소율=33.3% 평균제조=80초"
    ], lines
  end

  def test_완성이_없으면_평균은_0초다
    assert_equal "blended 전체=1 완성=0 취소율=100.0% 평균제조=0초",
                 lines_for(order("blended", 0, served: false)).first
  end

  def test_평균은_반올림한다
    assert_includes lines_for(order("blended", 320), order("blended", 275)).first, "평균제조=298초"
  end

  def test_주문이_하나도_없어도_합계는_나온다
    assert_equal ["합계 전체=0 완성=0 취소율=0.0% 평균제조=0초"], lines_for
  end
end
