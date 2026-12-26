# 메뉴 분류. 커피, 블렌디드, 베이커리처럼 주문이 모이는 단위
class Category < ApplicationRecord
  belongs_to :shop
  has_many :orders, dependent: :restrict_with_error
  has_many :assignments, dependent: :destroy
  has_many :baristas, through: :assignments

  validates :label, presence: true
  validates :name, presence: true, uniqueness: { scope: :shop_id }
end
