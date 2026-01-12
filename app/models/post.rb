class Post < ApplicationRecord
  belongs_to :space

  has_many :attachments, -> { order(position: :asc) }, dependent: :destroy

  accepts_nested_attributes_for :attachments, allow_destroy: true

  validates :message, presence: true

  scope :published, -> { where(published: true) }
end
