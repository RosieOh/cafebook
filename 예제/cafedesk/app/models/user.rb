class User < ApplicationRecord
  has_secure_password

  belongs_to :shop
  has_many :sessions, dependent: :destroy
  has_many :memos, dependent: :nullify

  enum :role, { barista: "barista", manager: "manager", admin: "admin" }, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 10 }, allow_nil: true

  def can_manage?
    manager? || admin?
  end
end
