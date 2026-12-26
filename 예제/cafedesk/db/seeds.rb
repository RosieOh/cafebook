# 몇 번을 실행해도 같은 결과가 나오게 쓴다(find_or_create_by!)
require "csv"

seoul = Shop.find_or_create_by!(code: "seoul") { |shop| shop.name = "서울점" }
busan = Shop.find_or_create_by!(code: "busan") { |shop| shop.name = "부산점" }

labels = { "coffee" => "커피", "blended" => "블렌디드", "bakery" => "베이커리" }
categories = labels.to_h do |name, label|
  [ name, seoul.categories.find_or_create_by!(name: name) { |category| category.label = label } ]
end
busan.categories.find_or_create_by!(name: "coffee") { |category| category.label = "커피" }

CSV.foreach(Rails.root.join("db/data/orders.csv"), headers: true) do |row|
  category = categories.fetch(row["category"])
  barista = row["barista"].presence && seoul.baristas.find_or_create_by!(name: row["barista"])
  category.assignments.find_or_create_by!(barista: barista) if barista

  Order.find_or_create_by!(external_id: row["id"]) do |order|
    order.category = category
    order.barista = barista
    order.ordered_at = Time.zone.parse(row["ordered_at"])
    order.wait_sec = row["wait_sec"]
    order.make_sec = row["make_sec"]
    order.result = row["result"]
  end
end

# 서울점은 앱이 채우고, 부산점은 DB에 직접 넣어 초기화가 빠진 상태를 흉내 낸다
DefaultSettings.apply(seoul)

# 개발용 계정. 운영에서는 만들지 않는다
unless Rails.env.production?
  [
    [ "minji@example.com", "민지", :barista, seoul ],
    [ "manager@example.com", "서울 관리자", :manager, seoul ],
    [ "busan@example.com", "부산 관리자", :manager, busan ],
    [ "admin@example.com", "전체 관리자", :admin, seoul ]
  ].each do |email, name, role, shop|
    User.find_or_create_by!(email_address: email) do |user|
      user.name = name
      user.role = role
      user.shop = shop
      user.password = "cafedesk-demo"
    end
  end
end

first_order = Order.find_by!(external_id: 1)
cancelled_order = Order.find_by!(external_id: 2)
minji = User.find_by(email_address: "minji@example.com")
Memo.find_or_create_by!(title: "우유를 두유로 바꿔 만듦") { |memo| memo.user = minji; memo.order = first_order; memo.status = :done }
Memo.find_or_create_by!(title: "쿠폰 챙겨 드리기") { |memo| memo.user = minji; memo.order = cancelled_order; memo.body = "기다리다 취소하심. 오후 3시에 다시 오신대요" }
Memo.find_or_create_by!(title: "교대 시간 변경") { |memo| memo.user = minji; memo.pinned = true; memo.body = "이번 주 금요일은 13시 교대" }

puts "매장 #{Shop.count} · 분류 #{Category.count} · 바리스타 #{Barista.count} · 주문 #{Order.count} · 메모 #{Memo.count}"
