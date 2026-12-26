require "test_helper"
require "capybara/selenium/driver"

# Capybara 3.40은 테스트가 끝날 때 Chrome에 origin "*"의 저장소를 지우라고 보낸다.
# 최신 Chrome(159에서 확인)이 이 값을 거절해서 쿠키만 지우는 명령으로 바꾼다.
# Capybara가 고쳐지면 이 모듈을 지운다.
module ClearCookiesOnReset
  private
    def execute_cdp(command, params = {})
      command == "Storage.clearDataForOrigin" ? super("Network.clearBrowserCookies") : super
    end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ClearCookiesOnReset)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1200, 900 ]
end
