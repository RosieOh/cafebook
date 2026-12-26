class Api::V1::BaseController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods

  before_action :authenticate_token

  rescue_from ActiveRecord::RecordNotFound do
    render_error "not_found", "찾는 기록이 없어요.", :not_found
  end

  private
    attr_reader :current_shop

    def authenticate_token
      token = authenticate_with_http_token { |plain, _options| ApiToken.find_by_plain(plain) }
      return render_error("unauthorized", "토큰이 없거나 틀려요.", :unauthorized) unless token

      @current_shop = token.shop
    end

    def render_error(code, message, status)
      render json: { error: { code: code, message: message } }, status: status
    end
end
