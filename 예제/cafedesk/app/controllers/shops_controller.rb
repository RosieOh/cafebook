class ShopsController < ApplicationController
  before_action :require_admin

  def new
    @shop = Shop.new
  end

  def create
    @shop = OpenShop.call(shop_params)

    if @shop.persisted?
      redirect_to root_path, notice: t(".opened", name: @shop.name)
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def shop_params
      params.expect(shop: [ :name, :code ])
    end
end
