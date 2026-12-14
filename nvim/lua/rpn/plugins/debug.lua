-- Prompt for program args, used by <leader>da ("Run with Args")
local function get_args(config)
	local args = type(config.args) == "function" and (config.args() or {}) or config.args or {}
	local args_str = type(args) == "table" and table.concat(args, " ") or args
	config = vim.deepcopy(config)
	config.args = function()
		local new_args = vim.fn.expand(vim.fn.input("Run with args: ", args_str))
		return require("dap.utils").splitstr(new_args)
	end
	return config
end

-- Ginkgo: find the nearest It/Describe/Context/... text above the cursor
local function ginkgo_nearest_spec()
	local pattern = [[\v<F?(It|Describe|Context|When|Specify|Entry|DescribeTable)\(\s*"]]
	-- search from end of the current line so a spec on the cursor line wins
	local view = vim.fn.winsaveview()
	vim.fn.cursor(vim.fn.line("."), vim.fn.col("$"))
	local lnum = vim.fn.search(pattern, "bcnW")
	vim.fn.winrestview(view)
	if lnum == 0 then
		return nil
	end
	local name = vim.fn.getline(lnum):match('%u%a*%(%s*"(.-)"')
	if not name then
		return nil
	end
	-- escape Go regexp metacharacters, -ginkgo.focus is a regexp
	return (name:gsub("[%^%$%(%)%.%[%]%*%+%?%{%}%|\\]", "\\%0"))
end

local function ginkgo_config(focus)
	local args = { "-ginkgo.v" }
	if focus and focus ~= "" then
		vim.list_extend(args, { "-ginkgo.focus", focus })
	end
	return {
		type = "go",
		name = "[Ginkgo] " .. (focus or "suite"),
		request = "launch",
		mode = "test",
		program = "./${relativeFileDirname}",
		args = args,
	}
end

local function debug_ginkgo_nearest()
	local focus = ginkgo_nearest_spec()
	if not focus then
		vim.notify("No Ginkgo spec found above cursor, running whole suite", vim.log.levels.WARN)
	end
	require("dap").run(ginkgo_config(focus))
end

-- Rust: build tests and pick a test binary (runs inside nvim-dap's coroutine)
-- Crate of the current file, so big workspaces only build that member
local function rust_crate_root()
	return vim.fs.root(0, "Cargo.toml") or vim.fn.getcwd()
end

local function cargo(args)
	local res = vim.system(vim.list_extend({ "cargo" }, args), { cwd = rust_crate_root(), text = true }):wait()
	if res.code ~= 0 then
		local err = vim.split(vim.trim(res.stderr or ""), "\n")
		vim.notify(
			"cargo " .. table.concat(args, " ") .. " failed:\n" .. table.concat(vim.list_slice(err, math.max(1, #err - 15)), "\n"),
			vim.log.levels.ERROR
		)
		return nil
	end
	return res.stdout or ""
end

local function pick_rust_test_binary()
	local stdout = cargo({ "test", "--no-run", "--message-format=json" })
	if not stdout then
		return require("dap").ABORT
	end
	local bins = {}
	for _, line in ipairs(vim.split(stdout, "\n")) do
		local ok, msg = pcall(vim.json.decode, line)
		if ok and type(msg) == "table" and msg.reason == "compiler-artifact" and msg.profile and msg.profile.test then
			if type(msg.executable) == "string" then
				table.insert(bins, msg.executable)
			end
		end
	end
	if #bins == 0 then
		vim.notify("cargo test --no-run produced no test binaries", vim.log.levels.ERROR)
		return require("dap").ABORT
	end
	if #bins == 1 then
		return bins[1]
	end
	local co = coroutine.running()
	vim.ui.select(bins, { prompt = "Test binary" }, function(choice)
		coroutine.resume(co, choice or require("dap").ABORT)
	end)
	return coroutine.yield()
end

-- Playwright: run from the folder holding the nearest playwright.config.* (e.g. qa/hexsafe2)
local function playwright_root()
	return vim.fs.root(0, { "playwright.config.ts", "playwright.config.js", "playwright.config.mts", "playwright.config.mjs" })
		or vim.fn.getcwd()
end

return {
	"mfussenegger/nvim-dap",
	recommended = true,
	desc = "Debugging support. Requires language specific adapters to be configured. (see lang extras)",
	dependencies = {
		{
			"rcarriga/nvim-dap-ui",
			dependencies = { "nvim-neotest/nvim-nio" },
      -- stylua: ignore
      keys = {
        { "<leader>du", function() require("dapui").toggle({ }) end, desc = "Dap UI" },
        { "<leader>de", function() require("dapui").eval() end, desc = "Eval", mode = {"n", "v"} },
      },
			opts = {},
		},
		{
			-- Owns the Go adapter ("go", via dlv) and the default Go configurations
			"leoluz/nvim-dap-go",
			config = function()
				require("dap-go").setup({
					dap_configurations = {
						{
							type = "go",
							name = "[Ginkgo] Debug package suite (focus prompt)",
							request = "launch",
							mode = "test",
							program = "./${relativeFileDirname}",
							args = function()
								local focus = vim.fn.input("Ginkgo focus regex (empty = all): ")
								return ginkgo_config(focus).args
							end,
						},
					},
				})
			end,
		},
		-- virtual text for the debugger
		-- { "theHamsta/nvim-dap-virtual-text", opts = {} },
	},

  -- stylua: ignore
  keys = {
    { "<leader>da", function() require("dap").continue({ before = get_args }) end, desc = "Run with Args" },
    { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
    { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input('Breakpoint condition: ')) end, desc = "Breakpoint Condition" },
    { "<leader>dc", function() require("dap").continue() end, desc = "Run/Continue" },
    { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to Cursor" },
    { "<leader>dg", function() require("dap").goto_() end, desc = "Go to Line (No Execute)" },
    { "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
    { "<leader>dI", function() require("dap").step_out() end, desc = "Step Out" },
    { "<leader>dj", function() require("dap").down() end, desc = "Down" },
    { "<leader>dk", function() require("dap").up() end, desc = "Up" },
    { "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
    { "<leader>do", function() require("dap").step_over() end, desc = "Step Over" },
    { "<leader>dp", function() require("dap").pause() end, desc = "Pause" },
    { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
    { "<leader>ds", function() require("dap").session() end, desc = "Session" },
    { "<leader>dx", function() require("dap").terminate() end, desc = "Terminate Session" },
    { "<leader>dw", function() require("dap.ui.widgets").hover() end, desc = "Widgets (Show values)" },
    -- Go
    { "<leader>dt", function() require("dap-go").debug_test() end, desc = "Debug Go Test (nearest func)" },
    { "<leader>dT", function() require("dap-go").debug_last_test() end, desc = "Debug Last Go Test" },
    { "<leader>dG", debug_ginkgo_nearest, desc = "Debug Ginkgo Spec (nearest)" },
  },

	config = function()
		local dap = require("dap")

		-- DAP javascript/typescript (js-debug-adapter from mason)
		dap.adapters["pwa-node"] = {
			type = "server",
			host = "localhost",
			port = "${port}",
			executable = { command = "js-debug-adapter", args = { "${port}" } },
		}
		-- launch.json entries often use type "node": route them to js-debug
		dap.adapters.node = function(cb, config)
			if config.type == "node" then
				config.type = "pwa-node"
			end
			local adapter = dap.adapters["pwa-node"]
			if type(adapter) == "function" then
				adapter(cb, config)
			else
				cb(adapter)
			end
		end

		local js_configs = {
			{
				name = "[NodeJS] Launch current file (node)",
				type = "pwa-node",
				request = "launch",
				program = "${file}",
				cwd = "${workspaceFolder}",
				skipFiles = { "<node_internals>/**" },
				sourceMaps = true,
			},
			{
				name = "[NodeJS] Launch current file (tsx)",
				type = "pwa-node",
				request = "launch",
				runtimeExecutable = "npx",
				runtimeArgs = { "tsx", "${file}" },
				cwd = "${workspaceFolder}",
				skipFiles = { "<node_internals>/**", "**/node_modules/**" },
				sourceMaps = true,
			},
			{
				name = "[NodeJS] Launch via npm:dev:debug",
				type = "pwa-node",
				request = "launch",
				cwd = "${workspaceFolder}",
				runtimeExecutable = "npm",
				runtimeArgs = { "run-script", "dev:debug" },
				skipFiles = { "<node_internals>/**" },
				sourceMaps = true,
			},
			{
				name = "[NodeJS] Attach to process",
				type = "pwa-node",
				request = "attach",
				processId = require("dap.utils").pick_process,
				-- node's inspector binds 127.0.0.1; "localhost" resolves to ::1 on macOS -> ECONNREFUSED
				address = "127.0.0.1",
				cwd = "${workspaceFolder}",
				sourceMaps = true,
			},
			{
				name = "[Playwright] Debug current test file",
				type = "pwa-node",
				request = "launch",
				cwd = playwright_root,
				runtimeExecutable = "npx",
				runtimeArgs = { "playwright", "test", "${file}", "--workers=1", "--timeout=0", "--headed" },
				console = "integratedTerminal",
				skipFiles = { "<node_internals>/**", "**/node_modules/**" },
				sourceMaps = true,
			},
			{
				name = "[Playwright] Debug current test file + Inspector",
				type = "pwa-node",
				request = "launch",
				cwd = playwright_root,
				runtimeExecutable = "npx",
				runtimeArgs = { "playwright", "test", "${file}", "--workers=1", "--timeout=0" },
				env = { PWDEBUG = "1" },
				console = "integratedTerminal",
				skipFiles = { "<node_internals>/**", "**/node_modules/**" },
				sourceMaps = true,
			},
		}
		-- only read source maps from the project, avoids "Could not read source map" spam from npm/node_modules
		for _, c in ipairs(js_configs) do
			c.resolveSourceMapLocations = { "${workspaceFolder}/**", "!**/node_modules/**" }
		end
		for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
			dap.configurations[ft] = js_configs
		end

		-- DAP rust (codelldb from mason)
		dap.adapters.codelldb = {
			type = "server",
			port = "${port}",
			executable = { command = "codelldb", args = { "--port", "${port}" } },
		}
		dap.configurations.rust = {
			{
				name = "[Rust] Build & launch binary",
				type = "codelldb",
				request = "launch",
				program = function()
					if not cargo({ "build" }) then
						return dap.ABORT
					end
					-- workspace members share the workspace's target dir
					local meta = cargo({ "metadata", "--no-deps", "--format-version", "1" })
					local target = meta and vim.json.decode(meta).target_directory or (vim.fn.getcwd() .. "/target")
					return vim.fn.input("Binary: ", target .. "/debug/", "file")
				end,
				cwd = "${workspaceFolder}",
				stopOnEntry = false,
			},
			{
				name = "[Rust] Build & debug tests (filter prompt)",
				type = "codelldb",
				request = "launch",
				program = pick_rust_test_binary,
				args = function()
					local filter = vim.fn.input("Test name filter (empty = all): ")
					return filter ~= "" and { filter } or {}
				end,
				cwd = "${workspaceFolder}",
				stopOnEntry = false,
			},
			{
				name = "[Rust] Attach to process",
				type = "codelldb",
				request = "attach",
				pid = require("dap.utils").pick_process,
			},
		}

		-- Go is configured by nvim-dap-go (see dependencies above)

		-- Define signs for DAP (breakpoints, logpoints, etc.)
		local dap_signs = {
			Breakpoint = { text = "🛑", texthl = "DiagnosticSignError" },
			BreakpointCondition = { text = "◆", texthl = "DiagnosticSignError" },
			BreakpointRejected = { text = "✖", texthl = "DiagnosticSignError" },
			LogPoint = { text = "📝", texthl = "DiagnosticSignInfo" },
			Stopped = { text = "▶", texthl = "DiagnosticSignWarn" },
		}
		for name, sign in pairs(dap_signs) do
			vim.fn.sign_define("Dap" .. name, sign)
		end

		-- Highlight for current line
		vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })

		-- VSCode launch.json support (auto-loaded by dap.continue())
		local ok, vscode = pcall(require, "dap.ext.vscode")
		if ok then
			local json = require("plenary.json")
			vscode.json_decode = function(str)
				return vim.json.decode(json.json_strip_comments(str))
			end
			local js_fts = { "javascript", "typescript", "javascriptreact", "typescriptreact" }
			vscode.type_to_filetypes["pwa-node"] = js_fts
			vscode.type_to_filetypes["node"] = js_fts
			vscode.type_to_filetypes["codelldb"] = { "rust" }
		end
	end,
}
