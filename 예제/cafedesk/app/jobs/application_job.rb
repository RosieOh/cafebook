class ApplicationJob < ActiveJob::Base
  # 트랜잭션 안에서 맡긴 잡은 커밋된 뒤에 줄을 세운다
  self.enqueue_after_transaction_commit = true

  retry_on ActiveRecord::Deadlocked
  # 잡이 돌기 전에 대상 기록이 지워졌다면 할 일이 없다
  discard_on ActiveJob::DeserializationError
end
