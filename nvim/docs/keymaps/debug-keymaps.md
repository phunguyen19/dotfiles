# Debug keymaps

`mfussenegger/nvim-dap` + `nvim-dap-ui` + `nvim-dap-go` (config: `lua/rpn/plugins/debug.lua`). Prefix `<leader>d`.

Adapters: `dlv` for Go (install with `go install github.com/go-delve/delve/cmd/dlv@latest`; it must support
your Go version). `js-debug-adapter` and `codelldb` come from Mason (`lua/rpn/plugins/lsp/mason.lua`).

`<leader>dc` opens a picker with the configs for the current filetype, plus any entries in
`.vscode/launch.json` (comments allowed). `${workspaceFolder}` is Neovim's cwd, so open Neovim at the
project root.

---

## Session

| Key          | Action                                                 |
| ------------ | ------------------------------------------------------ |
| `<leader>dc` | Run / continue (pick a config when nothing is running) |
| `<leader>da` | Run with args (prompts for program args)               |
| `<leader>dl` | Run last config again                                  |
| `<leader>dx` | Terminate session                                      |
| `<leader>dp` | Pause                                                  |
| `<leader>ds` | Show current session                                   |

## Breakpoints

| Key          | Action                                             |
| ------------ | -------------------------------------------------- |
| `<leader>db` | Toggle breakpoint                                  |
| `<leader>dB` | Conditional breakpoint (prompts for an expression) |

## Stepping

| Key          | Action                       |
| ------------ | ---------------------------- |
| `<leader>do` | Step over                    |
| `<leader>di` | Step into                    |
| `<leader>dI` | Step out                     |
| `<leader>dC` | Run to cursor                |
| `<leader>dg` | Go to line without executing |
| `<leader>dk` | Up one stack frame           |
| `<leader>dj` | Down one stack frame         |

## Inspect

| Key          | Action                                                        |
| ------------ | ------------------------------------------------------------- |
| `<leader>du` | Toggle dap-ui (scopes, stacks, watches, breakpoints, console) |
| `<leader>de` | Evaluate word under cursor / selection (normal + visual)      |
| `<leader>dw` | Hover widget with the value under cursor                      |
| `<leader>dr` | Toggle REPL                                                   |

## Go

| Key          | Action                                                                                        |
| ------------ | --------------------------------------------------------------------------------------------- |
| `<leader>dt` | Debug the Go test func under the cursor (`go test -run ^TestXxx$`)                            |
| `<leader>dT` | Debug the last Go test again                                                                  |
| `<leader>dG` | Debug the nearest Ginkgo spec (`It`/`Describe`/`Context`/`When`/`Entry`/...) above the cursor |

---

## Configs per language (`<leader>dc`)

### Go (nvim-dap-go)

| Config                                        | Use                                                        |
| --------------------------------------------- | ---------------------------------------------------------- |
| Debug                                         | Current file (`package main`)                              |
| Debug (Arguments) / (Arguments & Build Flags) | Same, prompts for args / build flags                       |
| Debug Package                                 | Current package                                            |
| Debug test / Debug test (go.mod)              | All tests in the current package                           |
| Attach                                        | Pick a running process                                     |
| [Ginkgo] Debug package suite (focus prompt)   | Prompts for a `-ginkgo.focus` regex, empty runs every spec |

Ginkgo: a suite has one Go test func (`TestXxxSuite`), so `<leader>dt` runs **every** spec. Use
`<leader>dG` (focus on the spec under the cursor) or the focus prompt to run one spec.

### JS / TS (`.js`, `.ts`, `.jsx`, `.tsx`)

| Config                                           | Use                                                                         |
| ------------------------------------------------ | --------------------------------------------------------------------------- |
| [NodeJS] Launch current file (node)              | `node <file>`                                                               |
| [NodeJS] Launch current file (tsx)               | `npx tsx <file>` (project needs `tsx`)                                      |
| [NodeJS] Launch via npm:dev:debug                | `npm run dev:debug`, child processes (nodemon, ts-node) are attached too    |
| [NodeJS] Attach to process                       | Pick a process started with `node --inspect` (port 9229)                    |
| [Playwright] Debug current test file             | `npx playwright test <file> --workers=1 --timeout=0 --headed`               |
| [Playwright] Debug current test file + Inspector | Same with `PWDEBUG=1` (Playwright Inspector, steps through browser actions) |

Playwright configs run from the folder of the nearest `playwright.config.*` (e.g. `qa/hexsafe2`).

### Rust (codelldb)

| Config                                     | Use                                     |
| ------------------------------------------ | --------------------------------------- |
| [Rust] Build & launch binary               | Build crate, prompt for binary          |
| [Rust] Build & debug tests (filter prompt) | Build tests, pick binary, prompt filter |
| [Rust] Attach to process                   | Pick a running process                  |

Cargo runs in the crate of the current file, so in a workspace only that member is built.

---

## Typical flow

1. `<leader>db` on a line
2. `<leader>dc` and pick a config (or `<leader>dG` / `<leader>dt` in Go tests)
3. `<leader>du` to open the UI
4. `<leader>do` / `<leader>di` / `<leader>dI` to step, `<leader>de` to evaluate
5. `<leader>dx` to stop

## Troubleshooting

- Nothing happens on `<leader>dc`: check `~/.local/state/nvim/logs/dap.log`, raise the level with
  `:lua require("dap").set_log_level("TRACE")`.
- Go `Version of Delve is too old`: reinstall `dlv` (see top).
- Breakpoint shows `✖` (rejected): the line has no compiled code (e.g. Rust code behind a
  `#[cfg(feature = ...)]` that is off, or a stale build).
- Attach can't connect: the target must be started with `--inspect`.

## Signs

| Sign | Meaning                |
| ---- | ---------------------- |
| 🛑   | Breakpoint             |
| ◆    | Conditional breakpoint |
| ✖    | Rejected breakpoint    |
| 📝   | Log point              |
| ▶    | Current stopped line   |
