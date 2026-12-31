# Obsidian keymaps

`obsidian-nvim/obsidian.nvim` (config: `lua/rpn/plugins/obsidian.lua`). Prefix `<leader>O` (capital O).

Vaults are set per machine in `lua/rpn/local.lua` (see `lua/rpn/local.example.lua`). The plugin
loads when you open a `.md` file inside a vault, on any `<leader>O` keymap, or on `:Obsidian`.

---

## Global (any buffer)

| Key | Action |
| --- | --- |
| `<leader>Of` | Find note (quick switch, Telescope) |
| `<leader>Os` | Grep the vault (Telescope live grep) |
| `<leader>On` | New note |
| `<leader>Or` | Rename note (updates backlinks) |
| `<leader>Om` | Move note to another folder (keeps the filename, does not rewrite links). Lists folders with `fd`, so hidden and gitignored ones are left out |
| `<leader>Ot` | Today's daily note |
| `<leader>Oy` | Previous workday's daily note |
| `<leader>Ob` | Backlinks to current note |
| `<leader>Ol` | Links in current note |
| `<leader>Og` | Tags |
| `<leader>Ow` | Switch vault (workspace) |
| `<leader>Oo` | Open current note in the Obsidian app |
| `<leader>Op` | Paste image from clipboard (saved to `_attachments`, needs `pngpaste`) |

## Visual mode

| Key | Action |
| --- | --- |
| `<leader>Ol` | Link selection to an existing note |
| `<leader>On` | Link selection to a new note |
| `<leader>Oe` | Extract selection into a new note |

## Vault markdown buffers (buffer-local)

| Key | Action |
| --- | --- |
| `<CR>` | Smart action: follow link, show notes for tag, toggle checkbox, fold heading |
| `gf` | Follow `[[link]]` under cursor |
| `]o` / `[o` | Next / previous link |
| `<leader>ch` | Toggle checkbox |

## LSP (obsidian-ls, uses the global LSP keymaps)

| Key | Action |
| --- | --- |
| `gd` | Go to the note, heading or block a link points to (Telescope) |
| `gR` | References to the note or heading under cursor (Telescope) |
| `<leader>rn` | Rename note, heading, tag or block id and update links |
| `<leader>ca` | Code actions |
| `gx` | Open link under cursor |

## Insert mode (LSP completion through nvim-cmp's `nvim_lsp` source)

| Trigger | Completes |
| --- | --- |
| `[[` | Note links |
| `[[##` / `[[^^` | Headings / blocks across the vault |
| `#` | Tags |
| `[^` | Footnotes |

Completion starts after 2 characters.

---

## Commands without a keymap

| Command | Action |
| --- | --- |
| `:Obsidian tomorrow` | Tomorrow's daily note |
| `:Obsidian today <n>` | Daily note `n` days from today (negative = past) |
| `:Obsidian dailies` | Pick from recent daily notes |
| `:Obsidian tags <tag>...` | Notes with the given tags |
| `:Obsidian follow_link [vsplit\|hsplit]` | Follow link in a split |
| `:Obsidian toc` | Table of contents for current note |
| `:Obsidian new_from_template` | New note from a template |
| `:Obsidian help` | Plugin docs |
