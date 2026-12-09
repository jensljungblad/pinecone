module ApplicationHelper
  # Until sites have a name setting, name the site after its owner.
  def site_name
    owner = User.find_by(admin: true)
    owner ? "#{owner.name.split.first}’s photos" : "Pinecone"
  end

  # The error for one form field, shown under it. Pair it with
  # field_error_aria on the input so screen readers read it too.
  def field_error(form, attribute)
    messages = form.object.errors.full_messages_for(attribute)
    return if messages.empty?

    tag.p(messages.to_sentence, class: "field__error", id: field_error_id(form, attribute))
  end

  def field_error_aria(form, attribute)
    return {} unless form.object.errors.include?(attribute)

    { invalid: true, describedby: field_error_id(form, attribute) }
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

  private

  def field_error_id(form, attribute)
    "#{form.field_id(attribute)}_error"
  end
end
