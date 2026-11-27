import { Plugin } from "@opencode/plugin/tui"
import { mkdirSync, renameSync, rmSync, writeFileSync } from "node:fs"
import { homedir } from "node:os"
import { join } from "node:path"

// Squeak starts each of its OpenCode terminals with SQUEAKXR_TERMINAL=<id>. The server
// does not know which session a TUI shows, so this TUI writes it to a file Squeak reads:
// ~/.local/state/opencode/squeakxr/<id>.json

const pollMs = 500
// Rewritten at least this often, so Squeak can tell a live TUI from a file left by one that died.
const heartbeatMs = 5000

export default Plugin.define({
  id: "squeakxr.terminal",
  setup(context) {
    const terminal = process.env.SQUEAKXR_TERMINAL
    if (!terminal || !/^[A-Za-z0-9_-]+$/.test(terminal)) return

    const directory = join(homedir(), ".local", "state", "opencode", "squeakxr")
    const file = join(directory, `${terminal}.json`)
    mkdirSync(directory, { recursive: true })

    let lastKey = ""
    let lastWrite = 0

    const report = () => {
      const route = context.ui.router.current() as { type?: string; sessionID?: string } | undefined
      const location = context.location ?? context.data.location.default()
      const state = {
        terminal,
        pid: process.pid,
        route: route?.type ?? null,
        sessionID: route?.type === "session" ? (route.sessionID ?? null) : null,
        directory: location?.directory ?? null,
      }
      const key = JSON.stringify(state)
      const now = Date.now()
      if (key === lastKey && now - lastWrite < heartbeatMs) return
      try {
        // Write then rename, so Squeak never reads half a file.
        writeFileSync(file + ".tmp", JSON.stringify({ ...state, updated: now }))
        renameSync(file + ".tmp", file)
        lastKey = key
        lastWrite = now
      } catch {
        // Windows refuses the rename while Squeak has the file open; the next poll retries.
      }
    }

    report()
    const timer = setInterval(report, pollMs)
    return () => {
      clearInterval(timer)
      rmSync(file, { force: true })
    }
  },
})
