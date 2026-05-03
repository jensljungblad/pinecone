class User < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :circles, through: :memberships
  has_many :reactions, dependent: :destroy
  has_many :comments, dependent: :destroy

  has_secure_password validations: false

  validates :username, presence: true, uniqueness: true, format: { with: /\A[a-zA-Z0-9]+\z/ }
  validates :password, length: { minimum: 8 }, allow_blank: true
  validates :name, presence: true
end
