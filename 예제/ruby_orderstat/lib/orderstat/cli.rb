module Orderstat
  # 명령줄과 만나는 곳. 출력할 곳을 밖에서 받아 테스트할 수 있게 한다.
  class CLI
    def initialize(out: $stdout, err: $stderr)
      @out = out
      @err = err
    end

    # 종료코드를 돌려준다. 0은 성공, 1은 실패.
    def run(argv)
      return fail_with("사용법: orderstat 파일.csv") unless argv.size == 1

      path = argv.first
      report = Report.new
      reader = Reader.new(path, on_skip: ->(number, reason) { @err.puts "건너뜀 #{number}행: #{reason}" })
      reader.each_order { |order| report.add(order) }

      @out.puts report.lines
      0
    rescue Errno::ENOENT
      fail_with("파일이 없어요: #{path}")
    rescue SystemCallError, Reader::BadHeader => error
      fail_with("읽을 수 없어요: #{path} (#{error.message})")
    end

    private

    def fail_with(message)
      @err.puts message
      1
    end
  end
end
