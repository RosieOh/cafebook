require_relative "test_helper"

class TestCLI < Minitest::Test
  SAMPLES = File.expand_path("../..", __dir__)
  EXPECTED = <<~TEXT
    bakery 전체=2 완성=2 취소율=0.0% 평균제조=150초
    blended 전체=3 완성=2 취소율=33.3% 평균제조=298초
    coffee 전체=5 완성=3 취소율=40.0% 평균제조=230초
    합계 전체=10 완성=7 취소율=30.0% 평균제조=226초
  TEXT

  def run_cli(*argv)
    out = StringIO.new
    err = StringIO.new
    code = Orderstat::CLI.new(out:, err:).run(argv)
    [code, out.string, err.string]
  end

  def test_정상_파일
    assert_equal [0, EXPECTED, ""], run_cli("#{SAMPLES}/orders.csv")
  end

  def test_깨진_줄은_건너뛰고_실제_줄_번호로_알린다
    code, out, err = run_cli("#{SAMPLES}/orders_broken.csv")

    assert_equal 0, code
    assert_equal EXPECTED, out
    assert_equal <<~TEXT, err
      건너뜀 12행: wait_sec가 숫자가 아님: "abc"
      건너뜀 13행: 칸이 7개여야 하는데 3개
    TEXT
  end

  def test_빈_줄도_줄_번호에는_들어간다
    Tempfile.create("orders") do |file|
      file.write("id,category,barista,ordered_at,wait_sec,make_sec,result\n\n1,coffee\n")
      file.close

      assert_equal "건너뜀 3행: 칸이 7개여야 하는데 2개\n", run_cli(file.path).last
    end
  end

  def test_파일이_없으면_종료코드_1
    assert_equal [1, "", "파일이 없어요: nope.csv\n"], run_cli("nope.csv")
  end

  def test_폴더를_주면_종료코드_1
    code, out, err = run_cli(SAMPLES)

    assert_equal 1, code
    assert_empty out
    assert_includes err, "읽을 수 없어요"
  end

  def test_머리글이_다르면_종료코드_1
    Tempfile.create("orders") do |file|
      file.write("name,age\nminji,30\n")
      file.close

      assert_equal 1, run_cli(file.path).first
    end
  end

  def test_인자가_없으면_사용법을_알린다
    assert_equal [1, "", "사용법: orderstat 파일.csv\n"], run_cli
  end
end
