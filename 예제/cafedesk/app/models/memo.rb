class Memo < ApplicationRecord
  belongs_to :order, optional: true
  belongs_to :user, optional: true # 로그인 기능 전에 쓴 메모는 쓴 사람이 없다

  enum :status, { waiting: "waiting", done: "done" }, validate: true

  normalizes :title, with: ->(title) { title.squish }

  validates :title, presence: true, length: { maximum: 50 }

  before_save :stamp_done_at, if: :will_save_change_to_status?

  scope :pinned_first, -> { order(pinned: :desc, created_at: :desc) }

  private
    def stamp_done_at
      self.done_at = done? ? Time.current : nil
    end
end
