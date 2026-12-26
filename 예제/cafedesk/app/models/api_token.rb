class ApiToken < ApplicationRecord
  belongs_to :shop

  validates :name, presence: true

  scope :active, -> { where(revoked_at: nil) }

  # 원문은 만들 때 한 번만 돌려준다. DB에는 지문(digest)만 남긴다
  def self.issue(shop:, name:)
    plain = SecureRandom.base58(32)
    create!(shop: shop, name: name, token_digest: digest(plain))
    plain
  end

  def self.find_by_plain(plain)
    active.find_by(token_digest: digest(plain))
  end

  def self.digest(plain)
    OpenSSL::Digest::SHA256.hexdigest(plain)
  end
end
