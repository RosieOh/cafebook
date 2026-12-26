class DashboardsController < ApplicationController
  def show
    @rows = CategoryReport.new(current_shop).rows
    @memos = current_user.memos.where(pinned: true).pinned_first
  end
end
