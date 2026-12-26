# 매장을 만들고 기본 설정까지 채운다. 둘 다 되거나, 둘 다 안 된다
class OpenShop
  def self.call(attributes)
    Shop.new(attributes).tap do |shop|
      Shop.transaction do
        DefaultSettings.apply(shop) if shop.save
      end
    end
  end
end
