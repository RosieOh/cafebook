class SettingsController < ApplicationController
  before_action :require_manager
  before_action :set_setting, only: %i[ edit update ]

  def index
    @settings = current_shop.settings.order(:key)
  end

  def edit
  end

  def update
    if @setting.update(setting_params)
      redirect_to settings_path, notice: t(".saved"), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  private
    # 매장은 주소나 폼이 아니라 로그인한 사람에게서 가져온다
    def set_setting
      @setting = current_shop.settings.find(params.expect(:id))
    end

    def setting_params
      params.expect(setting: [ :value ])
    end
end
