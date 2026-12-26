require "csv"

module Orderstat
  # CSV 한 줄을 Order로 바꾼다. 못 바꾸면 이유를 담아 BadLine을 올린다.
  class LineParser
    class BadLine < StandardError; end

    HEADER = %w[id category barista ordered_at wait_sec make_sec result].freeze
    RESULTS = %w[served cancelled].freeze

    def parse(line)
      row = to_row(line)
      raise BadLine, "category가 비어 있음" if row["category"].to_s.strip.empty?

      number(row, "wait_sec")
      Order.new(category: row["category"], make_sec: number(row, "make_sec"), served: served(row))
    end

    private

    def to_row(line)
      raise BadLine, "UTF-8이 아닌 글자가 있음" unless line.valid_encoding?

      cells = CSV.parse_line(line)
      unless cells.size == HEADER.size
        raise BadLine, "칸이 #{HEADER.size}개여야 하는데 #{cells.size}개"
      end

      HEADER.zip(cells).to_h
    rescue CSV::MalformedCSVError
      raise BadLine, "CSV 형식이 아님"
    end

    def number(row, name)
      text = row[name].to_s
      raise BadLine, "#{name}가 숫자가 아님: #{text.inspect}" unless text.match?(/\A\d+\z/)

      text.to_i
    end

    def served(row)
      result = row["result"].to_s
      raise BadLine, "모르는 result: #{result.inspect}" unless RESULTS.include?(result)

      result == "served"
    end
  end
end
