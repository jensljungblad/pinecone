class Attachment < ApplicationRecord
  DISPLAY_SIZE = 1600

  # A feed preview keeps the photo's shape between 4:5 (tall) and 1.91:1
  # (wide); anything beyond is cropped from the center (DESIGN.md, "Photos").
  FEED_RATIOS = (4.0 / 5)..1.91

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

  def feed_aspect_ratio
    aspect_ratio.clamp(FEED_RATIOS)
  end

  def feed_cropped?
    !FEED_RATIOS.cover?(aspect_ratio)
  end

  # Width and height of the feed preview: display_dimensions, trimmed to
  # feed_aspect_ratio.
  def feed_dimensions
    width, height = display_dimensions
    return [ width, height ] unless feed_cropped?

    if aspect_ratio < FEED_RATIOS.begin
      [ width, (width / feed_aspect_ratio).round ]
    else
      [ (height * feed_aspect_ratio).round, height ]
    end
  end
end
