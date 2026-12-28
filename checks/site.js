// Shared by the checks: serves the built site from output/ and lists its pages.
import { readdirSync } from "node:fs"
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

export async function serve() {
  const server = createServer(sirv(ROOT))
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve))
  return { url: `http://127.0.0.1:${server.address().port}`, close: () => server.close() }
}
