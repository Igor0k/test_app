import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tbody", "pageInfo", "prev", "next"]
  static values = { url: String, page: { type: Number, default: 1 } }

  connect() {
    this.load(this.pageValue)
  }

  prev() { this.load(this.pageValue - 1) }
  next() { this.load(this.pageValue + 1) }

  async load(page) {
    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("page", page)

    const response = await fetch(url, { headers: { Accept: "application/json" } })
    if (!response.ok) return

    const { posts, page: current, total_pages } = await response.json()
    this.pageValue = current
    this.render(posts, current, total_pages)
  }

  render(posts, current, totalPages) {
    this.tbodyTarget.innerHTML = posts.map(p => `
      <tr>
        <td><a href="${this.escapeAttribute(p.post_url)}">${p.id}</a></td>
        <td>${this.escape(p.title)}</td>
        <td><a href="${this.escapeAttribute(p.client_url)}">${this.escape(p.client_name)}</a></td>
        <td>${this.escape(p.body)}</td>
        <td>${new Date(p.created_at).toLocaleString()}</td>
      </tr>
    `).join("")

    this.pageInfoTarget.textContent = `Page ${current} of ${totalPages}`
    this.prevTarget.disabled = current <= 1
    this.nextTarget.disabled = current >= totalPages
  }

  escape(value) {
    const div = document.createElement("div")
    div.textContent = value ?? ""
    return div.innerHTML
  }

  escapeAttribute(value) {
    return this.escape(value).replace(/"/g, "&quot;")
  }
}
