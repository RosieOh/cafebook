class Api::V1::OrdersController < Api::V1::BaseController
  DEFAULT_LIMIT = 50
  MAX_LIMIT = 100

  def index
    orders = current_shop.orders.includes(:category, :barista).order(id: :desc)
    orders = orders.where(id: ...params[:before].to_i) if params[:before].present?
    page = orders.limit(limit + 1).to_a # 하나 더 읽어 다음 쪽이 있는지 안다
    has_more = page.size > limit
    page = page.first(limit)

    render json: {
      orders: page.map { |order| OrderJson.render(order) },
      next_before: has_more ? page.last.id : nil
    }
  end

  def show
    render json: OrderJson.render(current_shop.orders.find(params.expect(:id)))
  end

  private
    def limit
      (params[:limit].presence || DEFAULT_LIMIT).to_i.clamp(1, MAX_LIMIT)
    end
end
