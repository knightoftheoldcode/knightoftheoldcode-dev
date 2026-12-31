// Runs axe on every built page against WCAG 2.2 A and AA, in light and dark, wide and narrow.
// Also tabs through each page: the skip link comes first, focus reaches every link and
// button, and each stop shows an outline. An error in the browser console fails the page too, such
// as something the Content-Security-Policy in src/_headers blocked. axe can't judge everything: reading order and wording need a person.
import { AxeBuilder } from "@axe-core/playwright"
import { chromium } from "playwright-core"
import { pages, serve } from "./site.js"

const TAGS = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22a", "wcag22aa", "best-practice"]
const CONTROLS = "a[href], button"
const VIEWS = [
  { colorScheme: "light", viewport: { width: 1280, height: 800 } },
  { colorScheme: "dark", viewport: { width: 1280, height: 800 } },
  { colorScheme: "light", viewport: { width: 320, height: 640 } }, // 400% zoom, WCAG 1.4.10
]

async function axeProblems(page) {
  const { violations } = await new AxeBuilder({ page }).withTags(TAGS).analyze()
  return violations.flatMap(({ id, help, nodes }) =>
    nodes.map((node) => `${id}: ${help}\n    ${node.html}\n    ${node.failureSummary}`),
  )
}

async function overflowProblems(page) {
  const extra = await page.evaluate(
    () => document.documentElement.scrollWidth - document.documentElement.clientWidth,
  )
  return extra > 0 ? [`reflow: the page scrolls sideways by ${extra}px`] : []
}

async function keyboardProblems(page) {
  const problems = []
  const controls = await page.locator(CONTROLS).count()
  const reached = new Set()
  for (let stop = 0; stop < controls; stop++) {
    await page.keyboard.press("Tab")
    const focus = await page.evaluate((selector) => {
      const el = document.activeElement
      const style = getComputedStyle(el)
      return {
        index: [...document.querySelectorAll(selector)].indexOf(el),
        html: el.outerHTML.slice(0, 120),
        skip: el.matches(".skip"),
        outlined: style.outlineStyle !== "none" && Number.parseFloat(style.outlineWidth) > 0,
        visible: el.getBoundingClientRect().bottom > 0,
      }
    }, CONTROLS)
    if (stop === 0 && !focus.skip) problems.push(`keyboard: the skip link isn't first`)
    if (!focus.outlined) problems.push(`keyboard: no focus outline on ${focus.html}`)
    if (!focus.visible) problems.push(`keyboard: focus is off screen on ${focus.html}`)
    // A scrollable code block is a stop too, and not a control, so it earns one more Tab.
    if (focus.index === -1 && focus.html.startsWith("<pre")) stop--
    reached.add(focus.index)
  }
  reached.delete(-1)
  if (reached.size < controls)
    problems.push(`keyboard: Tab reached ${reached.size} of ${controls} links and buttons`)
  return problems
}

const site = await serve()
const browser = await chromium.launch(
  process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: "chrome" },
)
let failed = 0
try {
  for (const view of VIEWS) {
    const context = await browser.newContext(view)
    const label = `${view.colorScheme} ${view.viewport.width}px`
    await Promise.all(
      pages().map(async (path) => {
        const page = await context.newPage()
        const errors = []
        page.on("pageerror", (error) => errors.push(`script: ${error.message}`))
        page.on("console", (message) => {
          if (message.type() === "error") errors.push(`console: ${message.text()}`)
        })
        await page.goto(site.url + path)
        const problems = [
          ...(await axeProblems(page)),
          ...(await overflowProblems(page)),
          ...(await keyboardProblems(page)),
          ...errors,
        ]
        failed += problems.length
        console.log(`${problems.length ? "FAIL" : "ok  "} ${label} ${path}`)
        for (const problem of problems) console.log(`  ${problem}`)
      }),
    )
    await context.close()
  }
} finally {
  await browser.close()
  site.close()
}
if (failed) {
  console.error(`\n${failed} accessibility problems`)
  process.exit(1)
}
