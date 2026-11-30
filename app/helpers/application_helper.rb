module ApplicationHelper
  # Until sites have a name setting, name the site after its owner.
  def site_name
    owner = User.find_by(admin: true)
    owner ? "#{owner.name.split.first}’s photos" : "Pinecone"
  end

  def shared_with_label
    count = User.where(admin: false).count
    "Private · shared with #{pluralize(count, "person", plural: "people")}"
  end

  def icon(name, size: 20, **options)
    paths = {
      heart: '<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/>',
      comment: '<path d="M4 5h16v11H9l-5 4z"/>'
    }
    tag.svg(paths.fetch(name).html_safe, width: size, height: size, viewBox: "0 0 24 24",
            fill: "none", stroke: "currentColor", "stroke-width": 1.8,
            "stroke-linejoin": "round", "aria-hidden": true, **options)
  end
end
