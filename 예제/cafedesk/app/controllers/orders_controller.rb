class OrdersController < ApplicationController
  def index
    @orders = current_shop.orders.includes(:category, :barista).recent
    @orders = @orders.where(category_id: params[:category_id]) if params[:category_id].present?
    @orders = @orders.where(result: params[:result]) if params[:result].present?
    @categories = current_shop.categories.order(:label)
  end

  def show
    @order = current_shop.orders.find(params.expect(:id))
    @memo = Memo.new
  end
end
