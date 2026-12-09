class Post < ApplicationRecord
  has_many :reactions, as: :reactable, dependent: :destroy
  has_many :comments, -> { order(created_at: :asc) }, as: :commentable, dependent: :destroy
  has_many :attachments, -> { order(position: :asc) }, dependent: :destroy

  accepts_nested_attributes_for :attachments, allow_destroy: true

  validates :message, presence: true

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  def reacted_by?(user)
    return false unless user

    reactions.loaded? ? reactions.any? { |reaction| reaction.user_id == user.id } : reactions.exists?(user: user)
  end

  def newer
    Post.where("created_at > :t OR (created_at = :t AND id > :id)", t: created_at, id: id)
        .order(created_at: :asc, id: :asc).first
  end

  def older
    Post.where("created_at < :t OR (created_at = :t AND id < :id)", t: created_at, id: id)
        .newest_first.first
  end

  def photos
    attachments.select { |attachment| attachment.file.attached? }
  end

  # The photo the feed shows for this post (DESIGN.md, "Scrolling a feed").
  def preview_photo
    photos.first
  end

  # Photos grouped for the post layout: each landscape photo gets its own
  # row; consecutive portrait photos sit in pairs.
  def photo_rows
    photos.each_with_object([]) do |photo, rows|
      if photo.portrait? && rows.last&.size == 1 && rows.last.first.portrait?
        rows.last << photo
      else
        rows << [ photo ]
      end
    end
  end
end
