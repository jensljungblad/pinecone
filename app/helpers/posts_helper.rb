module PostsHelper
  AVATAR_COLORS = %w[ #D9A9A0 #3F6B5C #C98B4B #6E8FA8 #A9B58C #9C5C52 ].freeze

  # "Today", "Thursday" within the last week, otherwise "Oct 14" (or
  # "Oct 14, 2025" in another year).
  def friendly_date(time)
    date = time.to_date
    if date == Date.current then "Today"
    elsif date > 7.days.ago.to_date then date.strftime("%A")
    elsif date.year == Date.current.year then date.strftime("%b %-d")
    else date.strftime("%b %-d, %Y")
    end
  end

  # "45m", "2h", "3d", then a date.
  def short_time_ago(time)
    seconds = Time.current - time
    if seconds < 1.minute then "now"
    elsif seconds < 1.hour then "#{(seconds / 1.minute).floor}m"
    elsif seconds < 1.day then "#{(seconds / 1.hour).floor}h"
    elsif seconds < 7.days then "#{(seconds / 1.day).floor}d"
    else friendly_date(time)
    end
  end

  def avatar_color(user)
    AVATAR_COLORS[user.id % AVATAR_COLORS.size]
  end

  # The whole photo at its real aspect ratio. With feed: true, its shape is
  # kept within Attachment::FEED_RATIOS and the rest is cropped from the center.
  def photo_tag(photo, lazy: false, feed: false)
    width, height = feed ? photo.feed_dimensions : photo.display_dimensions
    image_tag photo.display_variant,
              width: width, height: height, alt: "", loading: (lazy ? "lazy" : "eager"),
              class: class_names("photo", "photo--pending" => !photo.dimensions?,
                                          "photo--cropped" => feed && photo.feed_cropped?),
              style: "--ratio: #{width} / #{height}; --ar: #{photo.aspect_ratio.round(4)}"
  end

  # "Liked by You, Ben and 7 others": you first, then the others in the order
  # they liked it.
  def liked_by_sentence(post, viewer: current_user)
    reactions = post.reactions.sort_by(&:created_at)
    mine, others = reactions.partition { |reaction| reaction.user_id == viewer&.id }
    names = mine.map { "You" } + others.map { |reaction| reaction.user.name.split.first }
    return if names.empty?

    shown = names.first(2)
    rest = names.size - shown.size
    parts = rest.positive? ? shown + [ pluralize(rest, "other") ] : shown
    "Liked by #{parts.to_sentence(two_words_connector: " and ", last_word_connector: " and ")}"
  end
end
