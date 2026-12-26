class Assignment < ApplicationRecord
  belongs_to :category
  belongs_to :barista

  validates :barista_id, uniqueness: { scope: :category_id }
end
