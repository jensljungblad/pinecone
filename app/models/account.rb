class Account < ApplicationRecord
  before_validation :ensure_join_code, on: :create

  validates :join_code, presence: true, uniqueness: true

  def reset_join_code
    update!(join_code: generate_join_code)
  end

  private

  def ensure_join_code
    self.join_code ||= generate_join_code
  end

  def generate_join_code
    SecureRandom.alphanumeric(12).scan(/.{4}/).join("-")
  end
end
