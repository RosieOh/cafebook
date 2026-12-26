module Orderstat
  # 분류 하나(또는 전체)의 숫자를 쌓는다.
  class Tally
    attr_reader :total, :served

    def initialize
      @total = 0
      @served = 0
      @make_sec = 0
    end

    def add(order)
      @total += 1
      return unless order.served?

      @served += 1
      @make_sec += order.make_sec
    end

    def cancel_rate
      return 0.0 if total.zero?

      (total - served) * 100.0 / total
    end

    def average_make
      return 0 if served.zero?

      (@make_sec.to_f / served).round
    end
  end

  # Order를 받아 분류별로 나누어 쌓고, 보고서 줄을 만든다.
  class Report
    def initialize
      @categories = Hash.new { |hash, name| hash[name] = Tally.new }
      @all = Tally.new
    end

    def add(order)
      @categories[order.category].add(order)
      @all.add(order)
    end

    def lines
      rows = @categories.sort_by { |name, _tally| name }
      rows << ["합계", @all]
      rows.map { |name, tally| format_line(name, tally) }
    end

    private

    def format_line(name, tally)
      format("%s 전체=%d 완성=%d 취소율=%.1f%% 평균제조=%d초",
             name, tally.total, tally.served, tally.cancel_rate, tally.average_make)
    end
  end
end
