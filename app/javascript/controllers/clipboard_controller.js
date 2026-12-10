import { Controller } from "@hotwired/stimulus"

// Copies a link, like a person's Secret Santa link, ready to paste into a message
export default class extends Controller {
  static targets = [ "source", "button" ]

  async copy() {
    await navigator.clipboard.writeText(this.sourceTarget.value)
    this.buttonTarget.textContent = "Copied"
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => { this.buttonTarget.textContent = "Copy" }, 2000)
  }

  // Selects the whole link, for copying it by hand
  select() {
    this.sourceTarget.select()
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
