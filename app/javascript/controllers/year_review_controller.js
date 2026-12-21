import { Controller } from "@hotwired/stimulus"

const TIP = 0.6 // how far down the screen the end of the branch line is
const HEAD_START = 0.15 // a pinned chart starts when its top is this far down the screen
const HOLD = 0.88 // and has finished by this much of the way, to leave time to read it

const clamp = (number) => Math.min(Math.max(number, 0), 1)

// Connects to data-controller="year-review" on 2026 in review.
// A branch line grows down the page with the scroll, and reaches each heading in turn. Two charts
// follow the scroll too, held in place meanwhile where they fit on the screen. The rest play once,
// as they come into view. The page is served in its finished state, so without JavaScript, or for
// people who prefer reduced motion, everything just shows.
export default class extends Controller {
  static targets = ["thread", "stop", "screen", "scene", "track", "chart", "share", "shareMonth", "month"]

  connect() {
    this.queueUpdate = this.queueUpdate.bind(this)
    this.moves = !window.matchMedia("(prefers-reduced-motion: reduce)").matches

    if (this.moves) {
      this.element.classList.add("is-animated")
      this.observeScenes()
      window.addEventListener("scroll", this.queueUpdate, { passive: true })
    }

    // Also runs once to begin with
    this.resizeObserver = new ResizeObserver(() => this.layout())
    this.resizeObserver.observe(this.element)
    this.resizeObserver.observe(this.screenTarget)
  }

  disconnect() {
    this.resizeObserver.disconnect()
    this.sceneObserver?.disconnect()
    window.removeEventListener("scroll", this.queueUpdate)
    cancelAnimationFrame(this.frame)
    this.frame = null
  }

  // Scenes that play once

  observeScenes() {
    // A scene starts once its top is a fifth of the way up the screen
    this.sceneObserver = new IntersectionObserver((entries) => this.play(entries), { rootMargin: "0px 0px -20% 0px" })
    // Going back to the page can bring up a copy where some have played already
    this.sceneTargets.filter((scene) => !scene.classList.contains("is-seen")).forEach((scene) => this.sceneObserver.observe(scene))
  }

  play(entries) {
    entries.filter((entry) => entry.isIntersecting).forEach(({ target }, index) => {
      this.sceneObserver.unobserve(target)
      // Scenes that arrive together follow one another
      target.style.setProperty("--n", index)
      target.classList.add("is-seen")
    })
  }

  // Following the scroll

  layout() {
    if (this.moves) this.trackTargets.forEach((track) => track.classList.toggle("is-pinned", this.fits(track)))

    // The line ends where it branches off to the last heading
    const top = this.threadTarget.getBoundingClientRect().top
    const end = this.stopTargets.at(-1).getBoundingClientRect().top
    this.threadTarget.style.height = `${end - top}px`

    if (this.moves) this.update()
  }

  fits(track) {
    const parts = track.firstElementChild.children
    const height = parts[parts.length - 1].getBoundingClientRect().bottom - parts[0].getBoundingClientRect().top
    return height + 32 <= this.screenTarget.offsetHeight
  }

  queueUpdate() {
    this.frame ||= requestAnimationFrame(() => {
      this.frame = null
      this.update()
    })
  }

  update() {
    const tip = window.innerHeight * TIP
    const thread = this.threadTarget.getBoundingClientRect()

    this.threadTarget.style.setProperty("--drawn", clamp((tip - thread.top) / thread.height))
    this.stopTargets.forEach((stop) => stop.classList.toggle("is-reached", stop.getBoundingClientRect().top <= tip))
    this.trackTargets.forEach((track) => this.follow(track))
  }

  follow(track) {
    const progress = clamp(track.classList.contains("is-pinned") ? this.pinnedProgress(track) : this.passingProgress(track))

    track.style.setProperty("--scrub", progress)
    if (track.contains(this.shareTarget)) this.showMonth(Math.min(Math.floor(progress * 12), 11))
  }

  pinnedProgress(track) {
    const screen = this.screenTarget.offsetHeight
    const { top, height } = track.getBoundingClientRect()
    const start = screen * HEAD_START
    return (start - top) / (height - screen + start) / HOLD
  }

  // From when the chart is a quarter of the way up the screen until its top nears the top
  passingProgress(track) {
    const chart = this.chartTargets.find((target) => track.contains(target))
    return (0.75 * window.innerHeight - chart.getBoundingClientRect().top) / (0.55 * window.innerHeight)
  }

  showMonth(index) {
    const { share, name } = this.monthTargets[index].dataset
    this.shareTarget.textContent = `${share}%`
    this.shareMonthTarget.textContent = name
  }
}
