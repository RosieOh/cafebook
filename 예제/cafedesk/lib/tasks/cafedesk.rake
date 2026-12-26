namespace :cafedesk do
  desc "CSV를 매장에 넣는다. 예) bin/rails 'cafedesk:import[seoul,db/data/orders.csv]'"
  task :import, %i[ shop_code path ] => :environment do |_task, args|
    shop = Shop.find_by!(code: args.fetch(:shop_code))
    result = ImportOrders.call(shop: shop, csv: File.read(args.fetch(:path)))
    puts "넣음 #{result.imported} · 이미 있음 #{result.skipped}"
  rescue ImportOrders::InvalidRow => error
    abort "넣지 않았어요. #{error.message}"
  end

  desc "모든 매장에 빠진 기본 설정을 채운다"
  task setup_shops: :environment do
    Shop.find_each { |shop| puts "#{shop.name}: #{DefaultSettings.apply(shop)}개 채움" }
  end
end
