// Fills in the footer's build log, in every page in output/, just before the deploy.
// The build can't know these numbers: Lighthouse scores the finished pages, and the deploy
// comes last. So the footer ships with placeholders, and CI passes the measured values here:
//   BUILD_SECONDS=4.2 LIGHTHOUSE=100 DEPLOY="deploy 12" node scripts/build-log.js
import { readdirSync, readFileSync, writeFileSync } from "node:fs"

const ROOT = new URL("../output/", import.meta.url).pathname
const FORMATS = {
  BUILD_SECONDS: /^\d+\.\d$/,
  LIGHTHOUSE: /^\d{1,3}$/,
  DEPLOY: /^(deploy \d+|preview)$/,
}

// A missing or odd value stops the deploy, so a wrong number never goes live.
for (const [name, format] of Object.entries(FORMATS)) {
  const value = process.env[name] ?? ""
  if (!format.test(value)) throw new Error(`${name} is "${value}", expected ${format}`)
}

const files = readdirSync(ROOT, { recursive: true }).filter((file) => file.endsWith(".html"))
if (files.length === 0) throw new Error("No pages in output/.")
for (const file of files) {
  let html = readFileSync(ROOT + file, "utf8")
  for (const name of Object.keys(FORMATS)) {
    if (!html.includes(`@@${name}@@`)) throw new Error(`${file} has no @@${name}@@ to fill in`)
    html = html.replaceAll(`@@${name}@@`, process.env[name])
  }
  writeFileSync(ROOT + file, html)
}
console.log(`Build log filled in on ${files.length} pages`)
