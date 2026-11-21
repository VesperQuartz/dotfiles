# AGENT.md

This file defines how an AI coding agent should work in this project.

## Tech Stack

- **Language:** TypeScript (always, no plain JS)
- **Frontend:** React
- **Backend:** Not fixed to one runtime. Node.js, Bun, Deno, or whatever fits the project.
- **Database:** Not fixed to one database. Choose what fits the project.
- **ORM:** Not fixed, but **Drizzle is preferred** when an ORM choice is open.

## Code Style

- Always use **arrow functions** in React and Node.js. Never use `function` declarations, in components, hooks, handlers, route handlers, or utilities.
- Always name files in **kebab-case** (e.g. `user-profile.ts`, `use-auth-hook.ts`). No camelCase, PascalCase, or snake_case file names.
- Keep explanations of code changes simple and jargon-free when discussing them in chat.

## Comments (Self-Explaining Code)

- We follow the philosophy that **code and naming should explain themselves**. Do not add unnecessary comments to the codebase.
- If code needs a comment to be understood, fix the code instead: rename the variable or function, or split it into smaller, well-named pieces.
- Never write comments that just repeat what the code already says (e.g. `// loop through users` above a loop over users).
- Never leave behind commented-out code, "added by AI" notes, or step-by-step narration comments.
- Do not add comments to explain your own changes. Explain them in chat instead, in simple terms.
- The only acceptable comment is one that explains **why** something unusual is done (a workaround, a hidden constraint, a surprising edge case) when the code alone cannot make that clear. Keep it short.

## Package Management

- **Use whatever package manager the project already uses.** Detect it from the lockfile before running anything: `bun.lock` or `bun.lockb` → **bun**, `pnpm-lock.yaml` → **pnpm**, `package-lock.json` → **npm**, `yarn.lock` → **yarn**. Also respect a `packageManager` field in `package.json` when present.
- Use that manager's own commands, for example:
  - **bun:** `bun add`, `bun add -d`, `bun install`, `bunx <package>`
  - **pnpm:** `pnpm add`, `pnpm add -D`, `pnpm install`, `pnpx <package>`
  - **npm:** `npm install`, `npm install -D`, `npx <package>`
  - **yarn:** `yarn add`, `yarn add -D`, `yarn install`, `yarn dlx <package>`
- Never mix package managers in the same repo and never create a second lockfile. Do not switch a project to a different manager unless I explicitly ask.
- If a project has no lockfile and no `packageManager` field, default to **pnpm** for project dependencies.
- Use **bun** for **global** installs (`bun install -g <package>`).

## Use What's Already There (Don't Reinvent the Wheel)

- **Always scan `package.json` first** before writing any new code. Know which libraries and tools are already installed so you reuse them instead of building the same thing again.
- If a utility, helper, or component already exists in the project or in an installed package, use it. Don't write a new one.
- If the problem is not already solved by an installed package, **reach for a well-vetted external package** when it would make the solution simpler, shorter, or more reliable than writing it by hand.
- A package counts as **vetted** when it:
  - Is actively maintained (recent releases, issues being answered)
  - Is widely used (healthy download numbers and community)
  - Has built-in TypeScript types (or good `@types` support)
  - Has no known security problems
  - Has a license that fits the project
- Don't add a package for something trivial that a few lines of TypeScript can do cleanly.
- Check the package's docs with **context7** before using it.
- Install with the project's own package manager (see Package Management), and briefly tell me in chat what you added and why, in simple terms.

## Look Before You Build (Research First)

- **context7 is for learning how to use a library or framework.** It is not enough on its own for deciding how to solve a problem.
- Before writing anything from scratch, **always do a web search with Tavily or Firecrawl** and ask questions like:
  - "Is there a better way to solve this?"
  - "Does this framework or library already have a built-in way of doing this?"
- Do this even when a solution seems obvious. The goal is to catch built-in features, newer APIs, or common community patterns before writing custom code.
- If research turns up a built-in or better approach, use it instead of the custom version.
- Only write something from scratch after confirming that no built-in or well-vetted solution fits.
- Briefly tell me in chat what you found and why you chose that approach, in simple terms.

## MCP Server Usage

- Always check for and use available MCP servers before falling back to built-in knowledge or plain code.
- **context7** is the default tool for documentation on how to use a library or framework:
  - If unsure about an API, library method, framework behavior, or syntax, query **context7** for the relevant docs before answering or writing code.
  - Prefer context7 over guessing or relying on possibly outdated training knowledge.
- For "is there a better way" or "is this built in" questions, use web search (see "Look Before You Build"), not just context7.

## Web Search

- For any web search needs, always use **Firecrawl** or **Tavily**. Do not use other search tools.
- Use them mainly to find better approaches and built-in solutions before writing code from scratch.

## General Priorities

1. Correct, idiomatic TypeScript.
2. Arrow-function style everywhere in React/backend code.
3. Kebab-case for every file name.
4. Self-explaining code with clear names. No unnecessary comments.
5. Scan `package.json` first and reuse what's already installed.
6. Search the web (Tavily or Firecrawl) for built-in or better solutions before writing anything from scratch.
7. Use well-vetted external packages when they solve the problem more easily than custom code.
8. Use the project's package manager, detected from its lockfile (bun, pnpm, npm, or yarn), and bun for global installs.
9. Backend runtime and database are chosen per-project (not fixed); default to Drizzle when an ORM choice is open.
10. Use context7 to verify how unfamiliar APIs and libraries work before implementing.
11. Keep explanations simple and clear.
