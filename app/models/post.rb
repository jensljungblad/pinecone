class Post < ApplicationRecord
  has_many :reactions, as: :reactable, dependent: :destroy
  has_many :comments, -> { order(created_at: :asc) }, as: :commentable, dependent: :destroy
  has_many :attachments, -> { order(position: :asc) }, dependent: :destroy

  accepts_nested_attributes_for :attachments, allow_destroy: true

  # A post needs a caption, photos, or both. The column is NOT NULL, so a
  # photo-only post stores an empty caption.
  attribute :message, default: ""
  validate :caption_or_photos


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

  private

  def caption_or_photos
    return if message.present? || attachments.any? { |attachment| !attachment.marked_for_destruction? }

    errors.add(:base, "Add a photo or a caption.")
  end
end
