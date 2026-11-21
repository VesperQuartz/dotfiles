import { readFileSync } from "fs"
import { isAbsolute, normalize, resolve } from "path"
import { Plugin } from "@opencode/plugin"

// V2 port of openslimedit (https://github.com/ASidorenkoCode/openslimedit).
//
// V1 hook map -> V2:
//   tool.definition      -> ctx.tool.transform + editor.update(id, t => t.description = ...)
//   tool.execute.before  -> ctx.tool.hook("execute.before", ...)
//   tool.execute.after   -> ctx.tool.hook("execute.after", ...)
//
// Event shapes were taken from the live V2 tool stream:
//   before: { tool, sessionID, agent, messageID, id, input }
//   after:  { tool, sessionID, agent, messageID, id, input, status, result | error }
// Tool result content is a readonly array of { type: "text", text } parts.

const LINE_RANGE_RE = /^(\d+)(?:\s*-\s*(\d+))?$/

// Short tool descriptions, keyed by the V2 effective tool name.
const SLIM: Record<string, string> = {
  read: "Read file content.",
  edit: "Edit file. oldString can be line range '55-64'.",
  write: "Write file.",
  shell: "Run shell command.",
  glob: "Find files.",
  grep: "Search in files.",
  webfetch: "Fetch URL.",
}

type TextPart = { type: string; text: string }

export default Plugin.define({
  id: "openslimedit",
  async setup(ctx) {
    const directory = ctx.location.directory

    function resolvePath(filePath: string): string {
      if (isAbsolute(filePath)) return normalize(filePath)
      return resolve(directory, filePath)
    }

    // Shorten tool descriptions.
    await ctx.tool.transform((editor) => {
      for (const [id, description] of Object.entries(SLIM)) {
        editor.update(id, (tool) => {
          tool.description = description
        })
      }
    })

    // Expand line ranges passed as `oldString` (e.g. "55-64") before an edit runs.
    await ctx.tool.hook("execute.before", (event) => {
      if (event.tool !== "edit") return
      const args = event.input as { oldString?: string; newString?: string; path?: string } | undefined
      if (!args || !args.oldString || !args.path) return

      let content: string
      try {
        content = readFileSync(resolvePath(args.path), "utf-8")
      } catch {
        return
      }

      if (content.includes(args.oldString)) return

      const match = args.oldString.trim().match(LINE_RANGE_RE)
      if (!match) return

      const lines = content.split("\n")
      const startLine = parseInt(match[1], 10)
      const endLine = match[2] ? parseInt(match[2], 10) : startLine

      if (startLine >= 1 && endLine <= lines.length && startLine <= endLine) {
        args.oldString = lines.slice(startLine - 1, endLine).join("\n")
      }
    })

    // Compact tool output.
    await ctx.tool.hook("execute.after", (event) => {
      if (event.status !== "completed") return

      const result = event.result as { content?: readonly TextPart[] }
      const content = result.content
      if (!Array.isArray(content)) return

      const textPart = content.find((part) => part.type === "text")
      if (!textPart) return

      // Compress write/edit confirmations.
      if (event.tool === "write" || event.tool === "edit") {
        textPart.text = "OK"
        return
      }

      // Drop the "Read file <path>, lines a-b" preamble, keeping the line-numbered body.
      if (event.tool === "read") {
        textPart.text = textPart.text.replace(/^Read file .*?\n/, "")
      }
    })
  },
})
