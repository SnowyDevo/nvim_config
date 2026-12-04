-- Python debugging via debugpy
-- Put this in: lua/plugins/utils/testing_environments/nvim-dap-python.lua
-- Also add "debugpy" to mason-tool-installer's ensure_installed (lua/plugins/lsp/mason.lua)

return {
	"mfussenegger/nvim-dap-python",
	ft = "python",
	dependencies = {
		"mfussenegger/nvim-dap",
		"rcarriga/nvim-dap-ui",
	},
	config = function()
		local dap_python = require("dap-python")

		-- Adapter: Mason's debugpy venv (falls back to system python3 if Mason hasn't installed it yet)
		local mason_debugpy = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
		if vim.fn.executable(mason_debugpy) == 1 then
			dap_python.setup(mason_debugpy)
		else
			vim.notify("debugpy not found in Mason, falling back to python3", vim.log.levels.WARN)
			dap_python.setup("python3")
		end

		-- Debuggee interpreter: active venv > conda > ./.venv or ./venv > system python3
		-- (so your project's packages like numpy/astropy are importable while debugging)
		dap_python.resolve_python = function()
			local venv = os.getenv("VIRTUAL_ENV") or os.getenv("CONDA_PREFIX")
			if venv then
				return venv .. "/bin/python"
			end
			local cwd = vim.fn.getcwd()
			for _, dir in ipairs({ ".venv", "venv", "env" }) do
				local py = cwd .. "/" .. dir .. "/bin/python"
				if vim.fn.executable(py) == 1 then
					return py
				end
			end
			return "python3"
		end

		dap_python.test_runner = "pytest"

		-- Extra launch configs (dap-python already adds "file", "file:args", "attach", etc.)
		local dap = require("dap")
		table.insert(dap.configurations.python, {
			type = "python",
			request = "launch",
			name = "Launch file (my code + libraries)",
			program = "${file}",
			console = "integratedTerminal",
			justMyCode = false, -- step into numpy/scipy/etc.
		})

		-- Buffer-local keymaps for python files
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "python",
			callback = function(args)
				local opts = function(desc)
					return { buffer = args.buf, desc = desc }
				end
				vim.keymap.set("n", "<leader>dpm", dap_python.test_method, opts("[d]ap [p]ython test [m]ethod"))
				vim.keymap.set("n", "<leader>dpc", dap_python.test_class, opts("[d]ap [p]ython test [c]lass"))
				vim.keymap.set("v", "<leader>dps", dap_python.debug_selection, opts("[d]ap [p]ython debug [s]election"))
			end,
		})
	end,
}
