class DailyStatsController < ApplicationController
  before_action :require_manager, only: :create

  def index
    @stats = DailyStat.where(category: current_shop.categories).includes(:category).order(date: :desc, category_id: :asc)
  end

  def create
    DailyStatJob.perform_later(Date.iso8601(params.expect(:date)))
    redirect_to daily_stats_path, notice: t(".queued")
  rescue Date::Error
    redirect_to daily_stats_path, alert: t(".bad_date")
  end
end
