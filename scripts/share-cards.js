// Draws the share card for each page: a 1200 x 630 PNG that social sites show with a link.
// plugins/builders/share_cards.rb runs this at the end of a build and passes the pages as JSON
// on stdin: { name, domain, cards: [{ title, category, description, file }] }. Needs Chrome.
// Colors, type and the mark come from brand/, and the fonts from the site's own fonts.css.
import { mkdirSync, readFileSync } from "node:fs"
import { dirname } from "node:path"
import { chromium } from "playwright-core"

const read = (path) => readFileSync(new URL(`../${path}`, import.meta.url), "utf8")

const escapeHtml = (text) =>
  text.replace(
    /[&<>"]/g,
    (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[char],
  )

// The card is a page with no address, so it can't load files. Put the fonts inside it.
const fonts = read("frontend/styles/fonts.css").replace(/url\("(.+?)"\)/g, (_, file) => {
  const data = readFileSync(new URL(`../node_modules/${file}`, import.meta.url), "base64")
  return `url("data:font/woff2;base64,${data}")`
})

// Twice the site's root size, so the token sizes suit a card that is mostly seen small.
const styles = `
  ${fonts}
  ${read("brand/tokens/tokens.css")}
  html { font-size: 32px; }
  body {
    box-sizing: border-box; width: 1200px; height: 630px; margin: 0;
    padding: var(--space-6); border-top: 10px solid var(--color-accent);
    display: grid; grid-template: 1fr auto / auto 1fr; gap: var(--space-5) var(--space-6);
    background: var(--color-ground); color: var(--color-text-soft);
    font: var(--text-sm) / var(--leading-code) var(--font-mono);
  }
  svg { width: 150px; color: var(--color-accent); align-self: center; }
  main { align-self: center; min-width: 0; }
  p { margin: 0 0 var(--space-3); color: var(--color-accent-text); }
  h1 {
    margin: 0; color: var(--color-text-strong); text-wrap: balance; overflow-wrap: anywhere;
    font: var(--weight-bold) var(--text-3xl) / var(--leading-tight) var(--font-heading);
  }
  h1 + p { margin: var(--space-4) 0 0; color: var(--color-text-soft); text-wrap: balance; }
  footer {
    grid-column: 1 / -1; padding-top: var(--space-4); border-top: 2px solid var(--color-line);
    display: flex; justify-content: space-between;
  }
  footer b { color: var(--color-text-strong); font-family: var(--font-heading); }
`

const card = ({ title, category, description }) => `<!doctype html>
  <html lang="en" data-theme="dark"><head><meta charset="utf-8"><style>${styles}</style></head><body>
    ${read("brand/mark/kotoc-mark-current.svg")}
    <main>
      ${category ? `<p>${escapeHtml(category)}</p>` : ""}
      <h1>${escapeHtml(title)}</h1>
      ${description ? `<p>${escapeHtml(description)}</p>` : ""}
    </main>
    <footer><b>${escapeHtml(name)}</b><span>${escapeHtml(domain)}</span></footer>
  </body></html>`

// Steps a long title down the type scale until it fits. Returns false if it never does.
const fitTitle = () => {
  const main = document.querySelector("main")
  const title = document.querySelector("h1")
  const available = 630 - 10 - 2 * 64 - 48 - document.querySelector("footer").offsetHeight
  for (const size of ["3xl", "2xl", "xl"]) {
    title.style.fontSize = `var(--text-${size})`
    if (main.offsetHeight <= available) return true
  }
  return false
}

const { name, domain, cards } = JSON.parse(readFileSync(0, "utf8"))
const browser = await chromium.launch(
  process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: "chrome" },
)
try {
  const page = await browser.newPage({ viewport: { width: 1200, height: 630 } })
  for (const { file, ...content } of cards) {
    await page.setContent(card(content))
    await page.evaluate(() => document.fonts.ready)
    if (!(await page.evaluate(fitTitle)))
      throw new Error(`Text too long for a card: ${content.title}`)
    mkdirSync(dirname(file), { recursive: true })
    await page.screenshot({ path: file })
  }
} finally {
  await browser.close()
}
console.log(`${cards.length} drawn`)
