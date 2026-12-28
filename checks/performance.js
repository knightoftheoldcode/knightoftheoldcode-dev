// Runs Lighthouse (mobile, simulated slow 4G) on one page per template and holds each to a
// budget. Scores wobble from run to run, so each page gets three runs and the median counts.
// The runs go one at a time: Lighthouse times the page, and a busy machine makes it look slow.
import { appendFileSync } from "node:fs"
import { launch } from "chrome-launcher"
import lighthouse from "lighthouse"
import { pages, serve } from "./site.js"

const RUNS = 3
const MIN_SCORES = { performance: 95, accessibility: 100, "best-practices": 100, seo: 100 }
const MAX_KB = 120 // everything the page loads, about 80 of it fonts; raise it on purpose, in a PR
const MAX_CLS = 0.05

const newestPost = pages().findLast((path) => path.startsWith("/posts/"))
const templates = ["/", "/about/", newestPost] // home, page and post layouts

const median = (values) => values.toSorted((a, b) => a - b)[Math.floor(values.length / 2)]

const site = await serve()
const chrome = await launch({ chromeFlags: ["--headless=new"] })
let failed = false
let lowest = 100
try {
  for (const path of templates) {
    const runs = []
    for (let run = 0; run < RUNS; run++) {
      const { lhr } = await lighthouse(site.url + path, { port: chrome.port, logLevel: "error" })
      if (lhr.runtimeError) throw new Error(`${path}: ${lhr.runtimeError.message}`)
      runs.push(lhr)
    }
    const scores = Object.fromEntries(
      Object.keys(MIN_SCORES).map((category) => [
        category,
        Math.round(100 * median(runs.map((lhr) => lhr.categories[category].score))),
      ]),
    )
    lowest = Math.min(lowest, ...Object.values(scores))
    const audit = (id) => median(runs.map((lhr) => lhr.audits[id].numericValue))
    const kb = Math.round(audit("total-byte-weight") / 102.4) / 10
    const cls = audit("cumulative-layout-shift")

    const problems = Object.entries(MIN_SCORES)
      .filter(([category, min]) => scores[category] < min)
      .map(([category, min]) => {
        const missed = runs[0].categories[category].auditRefs
          .filter(({ id, weight }) => weight > 0 && (runs[0].audits[id].score ?? 1) < 0.9)
          .map(({ id }) => id)
        return `${category} is ${scores[category]}, needs ${min} (${missed.join(", ")})`
      })
    if (kb > MAX_KB) problems.push(`page weight is ${kb} KB, budget ${MAX_KB} KB`)
    if (cls > MAX_CLS) problems.push(`layout shift is ${cls}, budget ${MAX_CLS}`)

    failed ||= problems.length > 0
    console.log(`${problems.length ? "FAIL" : "ok  "} ${path}`, scores, `${kb} KB, CLS ${cls}`)
    for (const problem of problems) console.log(`  ${problem}`)
  }
} finally {
  await chrome.kill()
  site.close()
}

// The footer's build log shows one number: the lowest score of any category on any page.
if (process.env.GITHUB_OUTPUT) appendFileSync(process.env.GITHUB_OUTPUT, `lighthouse=${lowest}\n`)

if (failed) process.exit(1)
