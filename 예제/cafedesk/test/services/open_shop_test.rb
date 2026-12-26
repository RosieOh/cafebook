require "test_helper"

class OpenShopTest < ActiveSupport::TestCase
  test "매장과 기본 설정을 함께 만든다" do
    shop = OpenShop.call(name: "대전점", code: "daejeon")

    assert shop.persisted?
    assert shop.set_up?
  end

  test "코드가 겹치면 아무것도 만들지 않는다" do
    assert_no_difference [ "Shop.count", "Setting.count" ] do
      shop = OpenShop.call(name: "또 서울", code: "seoul")
      assert_not shop.persisted?
      assert shop.errors.of_kind?(:code, :taken)
    end
  end

  test "기본 설정을 두 번 채워도 고친 값은 그대로다" do
    settings(:seoul_open).update!(value: "08:30")

    assert_equal 2, DefaultSettings.apply(shops(:seoul))
    assert_equal 0, DefaultSettings.apply(shops(:seoul))
    assert_equal "08:30", settings(:seoul_open).reload.value
  end
end
