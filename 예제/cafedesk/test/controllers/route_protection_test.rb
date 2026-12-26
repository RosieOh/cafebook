require "test_helper"

# 누군가 인증 필터를 주석으로 막으면 여기서 걸린다
class RouteProtectionTest < ActionDispatch::IntegrationTest
  PUBLIC = %w[ hello sessions passwords rails/health ].freeze

  test "공개하기로 한 곳을 빼면 로그인 없이 열리는 GET 주소가 없다" do
    open_paths = app_get_paths.reject do |path|
      get path
      response.redirect? && response.location == new_session_url || response.status == 401
    end

    assert_empty open_paths
  end

  private
    def app_get_paths
      Rails.application.routes.routes.filter_map do |route|
        controller = route.defaults[:controller]
        next if controller.nil? || route.verb != "GET" || controller.start_with?("turbo/") || PUBLIC.include?(controller)

        route.path.spec.to_s.delete_suffix("(.:format)").gsub(/:\w+/, "1")
      end
    end
end
