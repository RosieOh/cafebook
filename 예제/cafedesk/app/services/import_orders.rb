require "csv"

# 주문 기록 CSV를 한 매장에 넣는다. 한 줄이라도 틀리면 아무것도 넣지 않는다
class ImportOrders
  class InvalidRow < StandardError; end
  Result = Data.define(:imported, :skipped)

  def self.call(shop:, csv:)
    new(shop, csv).call
  end

  def initialize(shop, csv)
    @shop = shop
    @rows = CSV.parse(csv, headers: true)
  end

  def call
    imported = []

    Order.transaction do
      @rows.each.with_index(2) do |row, line|
        imported << import(row, line) unless Order.exists?(external_id: row["id"])
      end
      imported.map { |order| order.ordered_at.to_date }.uniq.each { |date| DailyStatJob.perform_later(date) }
    end

    Result.new(imported: imported.size, skipped: @rows.size - imported.size)
  end

  private
    def import(row, line)
      Order.create!(
        external_id: row["id"],
        category: @shop.categories.find_by!(name: row["category"]),
        barista: row["barista"].presence && @shop.baristas.find_or_create_by!(name: row["barista"]),
        ordered_at: row["ordered_at"],
        wait_sec: row["wait_sec"],
        make_sec: row["make_sec"],
        result: row["result"]
      )
    rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound => error
      raise InvalidRow, "#{line}번째 줄: #{error.message}"
    end
end
