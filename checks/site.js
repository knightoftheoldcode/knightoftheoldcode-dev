// Shared by the checks: serves the built site from output/ and lists its pages.
import { readdirSync, readFileSync } from "node:fs"
import { createServer } from "node:http"
import sirv from "sirv"

const ROOT = new URL("../output/", import.meta.url).pathname

// Every HTML page in the build, as a URL path, so a new page is checked without being listed.
export function pages() {
  const found = readdirSync(ROOT, { recursive: true })
    .filter((file) => file.endsWith(".html"))
    .map((file) => `/${file.replace(/(^|\/)index\.html$/, "$1")}`)
    .sort()
  if (found.length === 0) throw new Error("No pages in output/. Run bin/bridgetown deploy first.")
  return found
}

// The headers Cloudflare Pages will send, from the build's _headers file. Reads only the one
// rule the site has, for every path, and stops on anything else rather than guess.
function headers() {
  const [rule, ...lines] = readFileSync(`${ROOT}_headers`, "utf8")
    .split("\n")
    .map((line) => line.trim())
    .filter((line) => line && !line.startsWith("#"))
  if (rule !== "/*") throw new Error(`_headers starts with "${rule}", expected "/*"`)
  return lines.map((line) => {
    const [, name, value] = line.match(/^([\w-]+): (.+)$/) ?? []
    if (!name) throw new Error(`Can't read this line in _headers: ${line}`)
    return [name, value]
  })
}

export async function serve() {
  const sent = headers()
  const setHeaders = (res) => {
    for (const [name, value] of sent) res.setHeader(name, value)
  }
  const server = createServer(sirv(ROOT, { setHeaders }))
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve))
  return { url: `http://127.0.0.1:${server.address().port}`, close: () => server.close() }
}
