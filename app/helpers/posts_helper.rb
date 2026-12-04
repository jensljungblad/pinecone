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

  def photo_tag(photo, lazy: false, extra_class: nil)
    width, height = photo.display_dimensions
    image_tag photo.display_variant,
              width: width, height: height, alt: "", loading: (lazy ? "lazy" : "eager"),
              class: class_names("photo", extra_class, "photo--pending" => !photo.dimensions?),
              style: "--ratio: #{width} / #{height}; --ar: #{photo.aspect_ratio.round(4)}"
  end

  # "Ben, Clara and 7 others": who liked a post, in the order they liked it.
  def liked_by_names(post)
    names = post.reactions.sort_by(&:created_at).map { |reaction| reaction.user.name.split.first }
    return if names.empty?

    shown = names.first(2)
    others = names.size - shown.size
    parts = others.positive? ? shown + [ pluralize(others, "other") ] : shown
    parts.to_sentence(two_words_connector: " and ", last_word_connector: " and ")
  end

  # "Ben, Clara and 7 others liked this"
  def liked_by_sentence(post)
    names = liked_by_names(post)
    "#{names} liked this" if names
  end
end
