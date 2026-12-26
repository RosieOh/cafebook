import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "output"]
  static values = { max: Number }

  connect() {
    this.update()
  }

  update() {
    const left = this.maxValue - this.inputTarget.value.length
    this.outputTarget.textContent = left >= 0 ? `${left}자 더 쓸 수 있어요` : `${-left}자 넘었어요`
    this.outputTarget.classList.toggle("over", left < 0)
  }
}
