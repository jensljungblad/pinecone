import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["label"]
  static values = { text: String, label: { type: String, default: "Copied!" } }

  async copy(event) {
    event.preventDefault()
    await navigator.clipboard.writeText(this.textValue)

    const element = this.hasLabelTarget ? this.labelTarget : event.currentTarget
    const original = element.textContent
    element.textContent = this.labelValue
    setTimeout(() => { element.textContent = original }, 1500)
  }
}
