class Setting < ApplicationRecord
  belongs_to :shop

  validates :key, presence: true, uniqueness: { scope: :shop_id }
  validates :value, presence: true
end
