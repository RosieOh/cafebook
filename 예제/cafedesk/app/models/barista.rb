class Barista < ApplicationRecord
  belongs_to :shop
  has_many :assignments, dependent: :destroy
  has_many :categories, through: :assignments
  has_many :orders, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :shop_id }
end
