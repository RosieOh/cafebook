require "test_helper"
require "socket"

class KioskClientTest < ActiveSupport::TestCase
  test "키오스크 서버의 숫자를 읽는다" do
    with_kiosk(body: { active_orders: 3, waiting_orders: 1 }.to_json) do |url|
      status = KioskClient.new(url).status
      assert status.reachable?
      assert_equal [ 3, 1 ], [ status.active_orders, status.waiting_orders ]
    end
  end

  test "키오스크 서버가 꺼져 있으면 OFFLINE을 돌려준다" do
    port = TCPServer.open("127.0.0.1", 0) { |server| server.addr[1] }

    assert_equal KioskClient::OFFLINE, KioskClient.new("http://127.0.0.1:#{port}").status
  end

  test "엉뚱한 본문이 와도 OFFLINE을 돌려준다" do
    with_kiosk(body: "<html>점검 중</html>") do |url|
      assert_equal KioskClient::OFFLINE, KioskClient.new(url).status
    end
  end

  test "500이 오면 OFFLINE을 돌려준다" do
    with_kiosk(status: "500 Internal Server Error", body: "<html>오류</html>") do |url|
      assert_equal KioskClient::OFFLINE, KioskClient.new(url).status
    end
  end

  private
    # 요청 하나만 받아 정해진 본문을 돌려주는 작은 서버
    def with_kiosk(body:, status: "200 OK")
      server = TCPServer.new("127.0.0.1", 0)
      thread = Thread.new do
        client = server.accept
        client.gets("\r\n\r\n")
        client.write "HTTP/1.1 #{status}\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}"
        client.close
      end
      yield "http://127.0.0.1:#{server.addr[1]}"
    ensure
      thread&.kill
      server&.close
    end
end
