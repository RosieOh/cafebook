module Orderstat
  # 파일을 한 줄씩 읽어 Order를 블록으로 건넨다. 깨진 줄은 on_skip에 알린다.
  class Reader
    class BadHeader < StandardError; end

    def initialize(path, on_skip:)
      @path = path
      @on_skip = on_skip
      @parser = LineParser.new
    end

    def each_order
      File.open(@path, "r:bom|utf-8") do |file|
        check_header(file.gets)

        file.each_line.with_index(2) do |line, number|
          next if line == "\n" || line == "\r\n"

          yield @parser.parse(line)
        rescue LineParser::BadLine => error
          @on_skip.call(number, error.message)
        end
      end
    end

    private

    def check_header(line)
      return if line&.chomp == LineParser::HEADER.join(",")

      raise BadHeader, "머리글이 #{LineParser::HEADER.join(",")} 이어야 해요"
    end
  end
end
