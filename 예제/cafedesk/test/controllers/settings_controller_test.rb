require "test_helper"

class SettingsControllerTest < ActionDispatch::IntegrationTest
  test "바리스타는 볼 수 없다" do
    sign_in_as users(:minji)
    get settings_url

    assert_response :forbidden
  end

  test "관리자는 자기 매장 설정을 고친다" do
    sign_in_as users(:manager)
    patch setting_url(settings(:seoul_open)), params: { setting: { value: "08:30" } }

    assert_redirected_to settings_url
    assert_equal "08:30", settings(:seoul_open).reload.value
  end

  test "다른 매장 설정은 고칠 수 없다" do
    sign_in_as users(:manager)
    patch setting_url(settings(:busan_open)), params: { setting: { value: "08:30" } }

    assert_response :not_found
    assert_equal "10:00", settings(:busan_open).reload.value
  end

  test "빈 값을 저장하지 않는다" do
    sign_in_as users(:manager)
    patch setting_url(settings(:seoul_open)), params: { setting: { value: "" } }

    assert_response :unprocessable_content
    assert_equal "09:00", settings(:seoul_open).reload.value
  end
end
