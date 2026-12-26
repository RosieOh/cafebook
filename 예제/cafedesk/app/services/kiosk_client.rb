require "net/http"

# 키오스크 서버에 지금 상태를 묻는다. 키오스크 서버가 꺼져 있어도 예외를 밖으로 내보내지 않는다
class KioskClient
  Status = Data.define(:reachable, :active_orders, :waiting_orders) do
    alias_method :reachable?, :reachable
  end
  OFFLINE = Status.new(reachable: false, active_orders: nil, waiting_orders: nil)

  # 연결 거부·이름 풀이 실패·시간 초과·끊긴 응답·성공이 아닌 응답·엉뚱한 본문
  # Net::HTTPBadResponse는 StandardError를 바로 물려받아서 Net::ProtocolError로는 안 잡힌다
  EXPECTED_ERRORS = [ SystemCallError, SocketError, Timeout::Error, IOError,
                      Net::ProtocolError, Net::HTTPBadResponse, JSON::ParserError, KeyError ].freeze

  def initialize(base_url = Rails.configuration.x.kiosk_url)
    @uri = URI.join(base_url, "/status")
  end

  def status
    response = http.get(@uri.path)
    raise Net::HTTPBadResponse, "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    body = JSON.parse(response.body)
    Status.new(reachable: true, active_orders: body.fetch("active_orders"), waiting_orders: body.fetch("waiting_orders"))
  rescue *EXPECTED_ERRORS => error
    Rails.logger.warn("[kiosk] 상태 조회 실패: #{error.class} #{error.message}")
    OFFLINE
  end

  private
    def http
      Net::HTTP.new(@uri.host, @uri.port).tap do |http|
        http.use_ssl = @uri.scheme == "https"
        http.open_timeout = 1 # 초. 연결을 기다리는 시간
        http.read_timeout = 2 # 초. 응답을 기다리는 시간
        http.max_retries = 0  # 기본값 1이면 GET을 한 번 더 시도해 두 배로 기다린다
      end
    end
end
