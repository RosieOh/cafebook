require "test_helper"

class ApiTokenTest < ActiveSupport::TestCase
  test "원문은 저장하지 않고 지문으로 찾는다" do
    plain = ApiToken.issue(shop: shops(:seoul), name: "새 현황판")
    token = ApiToken.find_by_plain(plain)

    assert_equal "새 현황판", token.name
    assert_not_includes token.attributes.values, plain
  end
end
