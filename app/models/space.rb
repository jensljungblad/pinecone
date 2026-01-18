class Space < ApplicationRecord
  has_many :posts, dependent: :destroy

  before_create { self.join_code = generate_join_code unless public? }

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  def reset_join_code
    update!(join_code: generate_join_code) unless public?
  end

  private

  def generate_join_code
    SecureRandom.alphanumeric(12).scan(/.{4}/).join("-")
  end
end
