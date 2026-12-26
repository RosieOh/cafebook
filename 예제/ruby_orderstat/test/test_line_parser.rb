require_relative "test_helper"

class TestLineParser < Minitest::Test
  def setup
    @parser = Orderstat::LineParser.new
  end

  def test_완성한_주문을_읽는다
    order = @parser.parse("1,coffee,minji,2026-12-01 09:01:10,12,185,served\n")

    assert_equal "coffee", order.category
    assert_equal 185, order.make_sec
    assert_predicate order, :served?
  end

  def test_취소한_주문은_바리스타가_비어_있어도_된다
    order = @parser.parse("2,coffee,,2026-12-01 09:02:44,47,0,cancelled\n")

    refute_predicate order, :served?
  end

  def test_깨진_줄은_이유를_알려_준다
    {
      "12,bakery,hana\n" => "칸이 7개여야 하는데 3개",
      "1,coffee,a,t,abc,120,served\n" => 'wait_sec가 숫자가 아님: "abc"',
      "1,coffee,a,t,1,-5,served\n" => 'make_sec가 숫자가 아님: "-5"',
      "1,coffee,a,t,1,1_000,served\n" => 'make_sec가 숫자가 아님: "1_000"',
      "1,,a,t,1,5,served\n" => "category가 비어 있음",
      "1,coffee,a,t,1,5,lost\n" => '모르는 result: "lost"',
      "1,\"coffee,a,t,1,5,served\n" => "CSV 형식이 아님",
      "1,\xFF,a,t,1,5,served\n" => "UTF-8이 아닌 글자가 있음"
    }.each do |line, reason|
      error = assert_raises(Orderstat::LineParser::BadLine) { @parser.parse(line) }
      assert_equal reason, error.message
    end
  end
end
