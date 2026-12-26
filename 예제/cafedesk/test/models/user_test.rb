require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "이메일을 소문자로 맞춘다" do
    assert_equal "minji@example.com", User.new(email_address: " MINJI@example.com ").email_address
  end

  test "짧은 비밀번호를 받지 않는다" do
    user = users(:minji)

    assert_not user.update(password: "short")
    assert user.errors.of_kind?(:password, :too_short)
  end
end
