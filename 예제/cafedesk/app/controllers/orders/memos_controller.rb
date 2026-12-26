# 주문 상세 화면에서 바로 남기는 메모
class Orders::MemosController < ApplicationController
  def create
    @order = current_shop.orders.find(params.expect(:order_id))
    @memo = @order.memos.new(memo_params.merge(user: current_user))

    if @memo.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @order, notice: t("memos.create.saved") }
      end
    else
      render "orders/show", status: :unprocessable_content
    end
  end

  private
    def memo_params
      params.expect(memo: [ :title, :body ])
    end
end
