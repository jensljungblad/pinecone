import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static targets = ["grid", "dropzone", "picker"]
  static values = { fieldPrefix: String }

  connect() {
    this.newIndex = 1_000_000
    this.sortable = Sortable.create(this.gridTarget, {
      animation: 150,
      onEnd: () => this.updatePositions()
    })
    this.updatePositions()
  }

  disconnect() {
    this.sortable?.destroy()
  }

  openPicker(event) {
    if (event.target.closest(".attachment-item")) return
    this.pickerTarget.click()
  }

  filesPicked(event) {
    this.addFiles(event.target.files)
    event.target.value = ""
  }

  dragover(event) {
    event.preventDefault()
    this.dropzoneTarget.classList.add("is-dragover")
  }

  dragleave(event) {
    if (event.target === this.dropzoneTarget) {
      this.dropzoneTarget.classList.remove("is-dragover")
    }
  }

  drop(event) {
    event.preventDefault()
    this.dropzoneTarget.classList.remove("is-dragover")
    this.addFiles(event.dataTransfer.files)
  }

  addFiles(fileList) {
    Array.from(fileList).forEach((file) => {
      if (file.type.startsWith("image/")) this.addFile(file)
    })
  }

  addFile(file) {
    const index = this.newIndex++
    const prefix = this.fieldPrefixValue

    const item = document.createElement("div")
    item.className = "attachment-item"

    const fileInput = document.createElement("input")
    fileInput.type = "file"
    fileInput.name = `${prefix}[${index}][file]`
    fileInput.style.display = "none"
    const dt = new DataTransfer()
    dt.items.add(file)
    fileInput.files = dt.files

    const positionInput = document.createElement("input")
    positionInput.type = "hidden"
    positionInput.name = `${prefix}[${index}][position]`
    positionInput.dataset.attachmentPosition = ""
    positionInput.value = ""

    const img = document.createElement("img")
    img.className = "attachment-thumb"
    img.alt = ""
    const reader = new FileReader()
    reader.onload = (e) => { img.src = e.target.result }
    reader.readAsDataURL(file)

    const del = document.createElement("button")
    del.type = "button"
    del.className = "attachment-delete"
    del.setAttribute("aria-label", "Remove photo")
    del.dataset.action = "attachments#removeItem"
    del.innerHTML = `<span class="icon"><i class="fa-solid fa-xmark"></i></span>`

    item.append(fileInput, positionInput, img, del)
    this.gridTarget.appendChild(item)
    this.updatePositions()
  }

  removeItem(event) {
    event.stopPropagation()
    const item = event.currentTarget.closest(".attachment-item")
    const destroyInput = item.querySelector("[data-attachment-destroy]")
    if (destroyInput) {
      destroyInput.value = "1"
      item.style.display = "none"
    } else {
      item.remove()
    }
    this.updatePositions()
  }

  updatePositions() {
    let idx = 0
    this.gridTarget.querySelectorAll(".attachment-item").forEach((item) => {
      if (item.style.display === "none") return
      const positionInput = item.querySelector("[data-attachment-position]")
      if (positionInput) positionInput.value = idx
      idx++
    })
  }
}
