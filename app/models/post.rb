class Post < ApplicationRecord
  has_many :shares, as: :shareable, dependent: :destroy
  has_many :circles, through: :shares
  has_many :reactions, as: :reactable, dependent: :destroy
  has_many :comments, -> { order(created_at: :asc) }, as: :commentable, dependent: :destroy

  has_many :attachments, -> { order(position: :asc) }, dependent: :destroy

  accepts_nested_attributes_for :attachments, allow_destroy: true

  validates :message, presence: true

  scope :visible_to, ->(user) {
    if user.admin?
      all
    else
      joins(:circles).where(circles: { id: user.circle_ids }).distinct
    end
  }

  def reacted_by?(user)
    reactions.exists?(user: user)
  end
end
