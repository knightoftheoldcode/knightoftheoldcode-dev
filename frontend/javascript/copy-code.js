// Adds a copy button to every code block's bar. It needs JavaScript, so JavaScript adds it.
const status = document.createElement("p")
status.className = "visually-hidden"
status.setAttribute("role", "status")

for (const bar of document.querySelectorAll(".code-bar")) {
  const code = bar.parentElement.querySelector("pre")
  const button = document.createElement("button")
  button.type = "button"
  button.className = "copy"
  button.textContent = "Copy"

  let reset
  button.addEventListener("click", async () => {
    let result = "Copied"
    try {
      await navigator.clipboard.writeText(code.textContent.trimEnd())
    } catch {
      result = "Copy failed"
    }
    button.textContent = result
    status.textContent = result
    clearTimeout(reset)
    reset = setTimeout(() => {
      button.textContent = "Copy"
      status.textContent = ""
    }, 2000)
  })

  bar.append(button)
  document.body.append(status)
}
