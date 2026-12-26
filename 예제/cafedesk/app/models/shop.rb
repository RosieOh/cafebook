class Shop < ApplicationRecord
  has_many :categories, dependent: :restrict_with_error
  has_many :baristas, dependent: :restrict_with_error
  has_many :orders, through: :categories
  has_many :settings, dependent: :destroy
  has_many :users, dependent: :restrict_with_error
  has_many :api_tokens, dependent: :destroy

  validates :name, presence: true
  validates :code, presence: true, uniqueness: true, format: { with: /\A[a-z0-9_]+\z/ }

  # 초기 설정이 모두 있는지. DB에 직접 넣은 매장은 빠져 있을 수 있다
  def set_up?
    (DefaultSettings::VALUES.keys - settings.pluck(:key)).empty?
  end
end
