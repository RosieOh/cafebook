# 매장이 일하려면 있어야 하는 기본 설정을 채운다
module DefaultSettings
  VALUES = {
    "open_at" => "09:00",
    "close_at" => "21:00",
    "wait_limit_sec" => "60"
  }.freeze

  # 이미 있는 설정은 건드리지 않는다. 새로 넣은 개수를 돌려준다
  def self.apply(shop)
    rows = VALUES.map { |key, value| { shop_id: shop.id, key: key, value: value } }
    Setting.insert_all(rows, unique_by: %i[ shop_id key ]).length
  end
end
