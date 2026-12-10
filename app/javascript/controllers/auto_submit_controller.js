import { Controller } from "@hotwired/stimulus"

// Submits the form as soon as a field changes, like a person's language in a Secret Santa
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
