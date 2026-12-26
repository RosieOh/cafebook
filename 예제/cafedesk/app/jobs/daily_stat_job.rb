class DailyStatJob < ApplicationJob
  queue_as :default

  def perform(date)
    count = DailyStat.rebuild(date)
    logger.info("[daily_stat] #{date} 분류 #{count}개 집계")
  end
end
