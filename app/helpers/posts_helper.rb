module PostsHelper
  def post_date(post)
    format = post.created_at.year == Time.current.year ? "%B %-d" : "%B %-d, %Y"
    post.created_at.strftime(format)
  end

  def photo_tag(photo, lazy: false, extra_class: nil)
    width, height = photo.display_dimensions
    image_tag photo.display_variant,
              width: width, height: height, alt: "", loading: (lazy ? "lazy" : "eager"),
              class: class_names("photo", extra_class, "photo--pending" => !photo.dimensions?),
              style: "--ratio: #{width} / #{height}; --ar: #{photo.aspect_ratio.round(4)}"
  end

  # "Ben, Clara and 7 others liked this"
  def liked_by_sentence(post)
    names = post.reactions.map { |reaction| reaction.user.name.split.first }
    return if names.empty?

    shown = names.first(2)
    others = names.size - shown.size
    parts = others.positive? ? shown + [ pluralize(others, "other") ] : shown
    "#{parts.to_sentence(two_words_connector: " and ", last_word_connector: " and ")} liked this"
  end
end
