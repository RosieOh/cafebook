class HelloController < ApplicationController
  allow_unauthenticated_access

  def show
    @name = params[:name].presence || "손님"
    @memo_count = Memo.count
  end
end
