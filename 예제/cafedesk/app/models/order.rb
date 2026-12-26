class Order < ApplicationRecord
  belongs_to :category
  belongs_to :barista, optional: true
  has_many :memos, dependent: :nullify

  enum :result, { served: "served", cancelled: "cancelled" }, validate: true

  validates :external_id, presence: true, uniqueness: true
  validates :ordered_at, presence: true
  validates :wait_sec, :make_sec, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :barista, presence: true, if: :served?

  scope :recent, -> { order(ordered_at: :desc) }
  scope :on, ->(date) { where(ordered_at: date.all_day) }
  scope :waited_over, ->(seconds) { where(wait_sec: (seconds + 1)..) }
end
