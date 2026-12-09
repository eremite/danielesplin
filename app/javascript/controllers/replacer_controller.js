import { Controller } from "@hotwired/stimulus"
import { Tooltip } from "bootstrap"

export default class extends Controller {
  static targets = ["list"]
  static values = {
    url: String,
    settings: { type: Object, default: {} }
  }

  connect() {
    this.syncSettings(this.settingsValue)

    this.handleUpdate = (event) => {
      if (this.element.id && event.detail?.sourceId === this.element.id) return
      const nextSettings = event.detail?.settings ?? this.settingsValue ?? {}
      this.syncSettings(nextSettings)
    }

    window.addEventListener("replacers:updated", this.handleUpdate)
    this.render()
  }

  disconnect() {
    window.removeEventListener("replacers:updated", this.handleUpdate)
    this.disposeTooltips()
  }

  syncSettings(nextSettings) {
    this.allSettings = { ...(nextSettings || {}) }
    this.replacements = this.sortedCopy(this.allSettings.replacements)
    this.settingsValue = this.allSettings
    this.render()
  }
  sortedCopy(obj) {
    const entries = Object.entries(obj || {}).sort(([a], [b]) => a.localeCompare(b))
    return Object.fromEntries(entries)
  }

  initTooltips() {
    if (!this.hasListTarget) return
    const tooltipTriggerList = this.listTarget.querySelectorAll('[data-bs-toggle="tooltip"]')
    tooltipTriggerList.forEach(tooltipTriggerElement => {
      Tooltip.getInstance(tooltipTriggerElement)?.dispose()
      new Tooltip(tooltipTriggerElement)
    })
  }

  disposeTooltips() {
    if (!this.hasListTarget) return
    const tooltipTriggerList = this.listTarget.querySelectorAll('[data-bs-toggle="tooltip"]')
    tooltipTriggerList.forEach(el => {
      Tooltip.getInstance(el)?.dispose()
    })
    document.querySelectorAll("body > .tooltip").forEach(tip => tip.remove())
  }

  add(event) {
    event.preventDefault()
    const shortcut = prompt("Enter a shortcut/abbreviation.")
    if (!shortcut) return
    const replacement = prompt("What do you want to replace that with?")
    if (!replacement) return
    this.replacements[shortcut] = replacement
    this.saveReplacements()
  }

  remove(event) {
    event.preventDefault()
    const shortcut = event.currentTarget.dataset.shortcut
    if (Object.prototype.hasOwnProperty.call(this.replacements, shortcut)) {
      delete this.replacements[shortcut]
      this.saveReplacements()
    }
  }

  async saveReplacements() {
    this.syncSettings({ ...this.allSettings, replacements: this.replacements })
    this.render()

    if (!this.hasUrlValue) return

    const csrfToken = document.querySelector('meta[name="csrf-token"]')?.getAttribute("content")

    try {
      const response = await fetch(this.urlValue, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          ...(csrfToken ? { "X-CSRF-Token": csrfToken } : {})
        },
        body: JSON.stringify({
          user: {
            settings: this.allSettings
          }
        })
      })

      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`)
      }

      const data = await response.json()
      if (data.user && data.user.settings) {
        this.syncSettings(data.user.settings)
        this.render()
      }

      window.dispatchEvent(
        new CustomEvent("replacers:updated", {
          detail: { settings: this.allSettings, sourceId: this.element.id }
        })
      )
    } catch (error) {
      console.error("Failed to save settings to server", error)
    }
  }

  render() {
    if (!this.hasListTarget) return
    this.disposeTooltips()
    const entries = Object.entries(this.replacements)
    this.listTarget.innerHTML = entries.map(
      ([shortcut, replacement]) => `
        <span class="badge bg-body-secondary text-body border d-inline-flex align-items-center gap-1 p-1 me-1 mb-1"
              data-bs-toggle="tooltip"
              data-bs-title="${this.escapeAttr(replacement)}">
          <span class="font-monospace">${this.escapeHtml(shortcut)}</span>
          <button
            type="button"
            class="btn-close"
            style="width: 0.5em; height: 0.5em; font-size: 0.5rem;"
            aria-label="Remove"
            data-action="click->replacer#remove"
            data-shortcut="${this.escapeAttr(shortcut)}">
          </button>
        </span>`
    ).join("")
    this.initTooltips()
  }

  escapeHtml(str) {
    return String(str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
  }

  escapeAttr(str) {
    return this.escapeHtml(str).replace(/'/g, "&#39;")
  }

  expand(event) {
    // Allow space, standard punctuation, and symbols as triggers
    if (!/^[\s\p{P}\p{S}]$/u.test(event.key)) return
    const selection = window.getSelection()
    if (!selection || !selection.rangeCount) return
    const range = selection.getRangeAt(0)
    const node = range.startContainer
    if (node.nodeType !== Node.TEXT_NODE) return
    const cursorOffset = range.startOffset
    const textBeforeCursor = node.textContent.slice(0, cursorOffset)
    const match = textBeforeCursor.match(/(^|\s)(\w+)$/)
    if (!match) return
    const [, prefixSpace, word] = match
    if (!Object.prototype.hasOwnProperty.call(this.replacements, word)) return
    const replacement = this.replacements[word]
    event.preventDefault()
    const delimiter = event.key === " " ? " " : event.key + " "
    const expandedText = replacement + delimiter
    const matchIndex = match.index + prefixSpace.length
    const newText = node.textContent.slice(0, matchIndex) + expandedText + node.textContent.slice(cursorOffset)
    node.textContent = newText
    const newCursorPosition = matchIndex + expandedText.length
    const newRange = document.createRange()
    newRange.setStart(node, newCursorPosition)
    newRange.collapse(true)
    selection.removeAllRanges()
    selection.addRange(newRange)
    this.element.dispatchEvent(new Event("input", { bubbles: true }))
  }
}
