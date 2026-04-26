import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { text: String, label: { type: String, default: "Copied!" } }

  async copy(event) {
    event.preventDefault()
    await navigator.clipboard.writeText(this.textValue)

    const button = event.currentTarget
    const original = button.textContent
    button.textContent = this.labelValue
    setTimeout(() => { button.textContent = original }, 1500)
  }
}
