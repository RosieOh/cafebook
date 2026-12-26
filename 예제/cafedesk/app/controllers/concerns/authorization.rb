# 로그인한 사람이 무엇을 할 수 있는지 정한다
module Authorization
  extend ActiveSupport::Concern

  included do
    helper_method :current_user, :current_shop
  end

  private
    def current_user
      Current.user
    end

    def current_shop
      current_user.shop
    end

    def require_manager
      render "shared/forbidden", status: :forbidden unless current_user.can_manage?
    end

    def require_admin
      render "shared/forbidden", status: :forbidden unless current_user.admin?
    end
end
