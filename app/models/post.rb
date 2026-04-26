class Post < ApplicationRecord
  has_many :shares, as: :shareable, dependent: :destroy
  has_many :circles, through: :shares

  has_many :attachments, -> { order(position: :asc) }, dependent: :destroy

  accepts_nested_attributes_for :attachments, allow_destroy: true

  validates :message, presence: true
  validates :circles, presence: true

  scope :published, -> { where(published: true) }
end
