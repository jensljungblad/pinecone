class Attachment < ApplicationRecord
  DISPLAY_SIZE = 1600

  belongs_to :post

  has_one_attached :file

  validates :file, presence: true

  # Width and height of the original, from Active Storage's analyzed metadata.
  # Nil until analysis has run; callers treat the photo as square until then.
  def width
    file.metadata[:width] if file.attached?
  end

  def height
    file.metadata[:height] if file.attached?
  end

  def dimensions?
    width.to_i.positive? && height.to_i.positive?
  end

  def aspect_ratio
    dimensions? ? width.to_f / height : 1.0
  end

  def portrait?
    aspect_ratio < 1
  end

  # Uncropped variant used wherever someone looks at the photo.
  def display_variant
    file.variant(resize_to_limit: [ DISPLAY_SIZE, DISPLAY_SIZE ])
  end

  # Width and height of display_variant, so <img> tags can reserve space.
  def display_dimensions
    return [ DISPLAY_SIZE, DISPLAY_SIZE ] unless dimensions?

    scale = [ DISPLAY_SIZE.to_f / [ width, height ].max, 1.0 ].min
    [ (width * scale).round, (height * scale).round ]
  end
end
