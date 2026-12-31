-- vaults are per machine: set obsidian_vaults in lua/rpn/local.lua (see local.example.lua)
local ok, machine = pcall(require, "rpn.local")
local vaults = (ok and type(machine) == "table" and machine.obsidian_vaults) or {}

-- load only for markdown files inside a vault (or via the keymaps below)
local vault_patterns = {}
for _, v in ipairs(vaults) do
	table.insert(vault_patterns, vim.fn.expand(v.path) .. "/*.md")
end

return {
	"obsidian-nvim/obsidian.nvim",
	version = "*",
	enabled = #vaults > 0,
	dependencies = {
		"nvim-telescope/telescope.nvim",
	},
	event = {
		"BufReadPre " .. table.concat(vault_patterns, ","),
		"BufNewFile " .. table.concat(vault_patterns, ","),
	},
	cmd = { "Obsidian" },
	keys = {
		{ "<leader>Of", "<cmd>Obsidian quick_switch<cr>", desc = "Obsidian: find note" },
		{ "<leader>Os", "<cmd>Obsidian search<cr>", desc = "Obsidian: grep vault" },
		{ "<leader>On", "<cmd>Obsidian new<cr>", desc = "Obsidian: new note" },
		{ "<leader>Ot", "<cmd>Obsidian today<cr>", desc = "Obsidian: today's daily note" },
		{ "<leader>Oy", "<cmd>Obsidian yesterday<cr>", desc = "Obsidian: yesterday's daily note" },
		{ "<leader>Ob", "<cmd>Obsidian backlinks<cr>", desc = "Obsidian: backlinks" },
		{ "<leader>Ol", "<cmd>Obsidian links<cr>", desc = "Obsidian: links in note" },
		{ "<leader>Og", "<cmd>Obsidian tags<cr>", desc = "Obsidian: tags" },
		{ "<leader>Ow", "<cmd>Obsidian workspace<cr>", desc = "Obsidian: switch vault" },
		{ "<leader>Oo", "<cmd>Obsidian open<cr>", desc = "Obsidian: open in app" },
		{ "<leader>Or", "<cmd>Obsidian rename<cr>", desc = "Obsidian: rename note" },
		{ "<leader>Op", "<cmd>Obsidian paste_img<cr>", desc = "Obsidian: paste image" },
		{
			"<leader>Om",
			function()
				require("rpn.utils.obsidian-move").move_note()
			end,
			desc = "Obsidian: move note to folder",
		},
		{ "<leader>Ol", ":Obsidian link<cr>", mode = "v", desc = "Obsidian: link selection" },
		{ "<leader>On", ":Obsidian link_new<cr>", mode = "v", desc = "Obsidian: link selection to new note" },
		{ "<leader>Oe", ":Obsidian extract_note<cr>", mode = "v", desc = "Obsidian: extract to new note" },
	},
	opts = {
		legacy_commands = false,
		workspaces = vaults,
		-- show raw markdown: no concealed links/checkbox rendering
		ui = { enabled = false },
		-- notes are named by title like in the Obsidian app, not zettel ids
		note_id_func = function(title)
			return title or tostring(os.time())
		end,
		new_notes_location = "notes_subdir",
		-- don't rewrite existing notes with YAML frontmatter on save
		frontmatter = { enabled = false },
		completion = { min_chars = 2 },
		picker = { name = "telescope.nvim" },
		attachments = { folder = "_attachments" },
		callbacks = {
			enter_note = function()
				vim.keymap.set("n", "<leader>ch", "<cmd>Obsidian toggle_checkbox<cr>", {
					buffer = true,
					desc = "Obsidian: toggle checkbox",
				})
			end,
		},
	},
}
